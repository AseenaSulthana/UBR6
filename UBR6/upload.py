'''from flask import request, jsonify, session
from database import get_db_connection, generate_custom_id, allowed_file, get_file_dimensions
import os
import datetime
import json
import logging
from werkzeug.utils import secure_filename

logger = logging.getLogger(__name__)

def upload_project():
    try:
        if 'user_id' not in session:
            return jsonify({'error': 'Authentication required'}), 401
        
        user_id = session['user_id']
        project_name = request.form.get('project_name')
        purpose = request.form.get('purpose')
        consultation = request.form.get('consultation', 'false').lower() == 'true'
        description = request.form.get('description', '')
        
        if not all([project_name, purpose]):
            return jsonify({'error': 'Missing required fields: project_name and purpose are required'}), 400
        
        if purpose not in ['personal', 'industry', 'functional', 'ideal']:
            return jsonify({'error': 'Invalid purpose value'}), 400
        
        # Map purpose for quotes and projects tables
        quote_purpose = 'personal' if purpose in ['personal', 'functional'] else 'industry'
        
        if 'files' not in request.files:
            return jsonify({'error': 'No files uploaded'}), 400
        
        files = request.files.getlist('files')
        if not files or files[0].filename == '':
            return jsonify({'error': 'No files selected'}), 400

        # Ensure upload folder exists and is writable
        from app import app
        os.makedirs(app.config['UPLOAD_FOLDER'], exist_ok=True)
        if not os.access(app.config['UPLOAD_FOLDER'], os.W_OK):
            return jsonify({'error': 'Upload directory is not writable'}), 500
        
        connection = get_db_connection()
        if not connection:
            return jsonify({'error': 'Database connection failed'}), 500
        
        cursor = connection.cursor()
        
        year = datetime.datetime.now().strftime('%Y')
        project_id = generate_custom_id('project', year, user_id)
        file_count = len([f for f in files if allowed_file(f.filename)])
        
        project_data = (
            project_id, user_id, project_name, quote_purpose, file_count, consultation,
            description, 0.0, 'uploaded', datetime.datetime.now()
        )
        
        cursor.execute('''
            INSERT INTO projects (project_id, user_id, project_name, purpose, file_count, consultation,
                                 description, amount, status, created_at)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        ''', project_data)
        
        uploaded_files = []
        for file in files:
            if file and allowed_file(file.filename):
                file_extension = file.filename.rsplit('.', 1)[1].lower()
                original_filename = file.filename
                sanitized_filename = secure_filename(file.filename)
                file_path = os.path.join(app.config['UPLOAD_FOLDER'], sanitized_filename)

                file.save(file_path)
                
                dimensions, volume = get_file_dimensions(file_path, file_extension)
                file_id = generate_custom_id('file', year, project_id=project_id)
                quality = request.form.get(f'quality_{original_filename}', '0.2mm - 0.4mm Nozzle (Default)')
                file_description = request.form.get(f'file_description_{original_filename}', '')
                cursor.execute('''
                    INSERT INTO project_files (file_id, project_id, filename, file_path, file_size, file_type, is_configured,
                                              print_type, material, color, infill_percentage, scale, post_processing, dimensions, volume, created_at, quality, file_description)
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                ''', (
                    file_id, project_id, sanitized_filename, file_path, os.path.getsize(file_path), file_extension, False,
                    None, None, None, 20, 1.0, json.dumps({"painting": False, "electroplating": False}),
                    json.dumps(dimensions), volume, datetime.datetime.now(), quality, file_description
                ))
                uploaded_files.append({
                    'id': file_id,
                    'original_name': original_filename,
                    'path': f"/static/uploads/{sanitized_filename}",
                    'size': os.path.getsize(file_path),
                    'dimensions': dimensions,
                    'volume': volume,
                    'is_configured': False,
                    'painting': False,
                    'electroplating': False,
                    'project_id': project_id,
                    'quality': quality,
                    'file_description': file_description
                })
            else:
                connection.rollback()
                cursor.close()
                connection.close()
                return jsonify({'error': f'Invalid file format: {file.filename}'}), 400

        if not uploaded_files:
            connection.rollback()
            cursor.close()
            connection.close()
            return jsonify({'error': 'No valid files uploaded'}), 400

        # Set projects.amount to 0.0 (or another logic if needed)
        cursor.execute('''
            UPDATE projects
            SET amount = %s
            WHERE project_id = %s
        ''', (0.0, project_id))

        # Fetch projects.amount for quotes.quote_price
        cursor.execute('SELECT amount FROM projects WHERE project_id = %s', (project_id,))
        project_amount = cursor.fetchone()[0]

        # Insert into quotes table with quote_price = projects.amount
        quote_id = generate_custom_id('quote', year, user_id=user_id)
        quote_data = (
            quote_id, project_id, user_id, project_name, session.get('name', 'User'),
            quote_purpose, file_count, consultation, description, project_amount
        )
        cursor.execute('''
            INSERT INTO quotes (quote_id, project_id, user_id, project_name, user_name,
                               purpose, file_count, consultation, description, quote_price)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        ''', quote_data)

        try:
            valid_files = [f for f in uploaded_files if f['dimensions']['x'] > 0 and f['dimensions']['y'] > 0 and f['dimensions']['z'] > 0]
            if valid_files:
                max_dimensions = {
                    'x': max(f['dimensions']['x'] for f in valid_files),
                    'y': max(f['dimensions']['y'] for f in valid_files),
                    'z': max(f['dimensions']['z'] for f in valid_files)
                }
            else:
                max_dimensions = {'x': 0, 'y': 0, 'z': 0}
            total_volume = sum(f['volume'] for f in uploaded_files if f['volume'] > 0)
            logger.info(f"Project {project_id} dimensions: {max_dimensions}, volume: {total_volume}, amount: {project_amount}, quote_price: {project_amount}")
        except Exception as e:
            logger.error(f"Error calculating project dimensions or amount: {str(e)}")
            connection.rollback()
            cursor.close()
            connection.close()
            return jsonify({'error': 'Failed to calculate project dimensions or amount'}), 500

        connection.commit()
        cursor.close()
        connection.close()

        return jsonify({
            'message': 'Project uploaded successfully',
            'project_id': project_id,
            'quote_id': quote_id,
            'uploaded_files': uploaded_files
        }), 201

    except Exception as e:
        logger.error(f"Error in upload_project: {str(e)}")
        if 'connection' in locals():
            connection.rollback()
            cursor.close()
            connection.close()
        return jsonify({'error': 'Failed to upload project'}), 500 