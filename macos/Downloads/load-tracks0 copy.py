import pandas as pd
import psycopg2

# Database connection parameters
DB_HOST = 'pg.pg4e.com'
DB_NAME = 'pg4e_be40935969'
DB_USER = 'pg4e_be40935969'
DB_PASS = 'pg4e_p_e24e49ed4f7a3f0'

# Load CSV data
csv_file_path = '/home/rudnikova/tracks.csv'
tracks_df = pd.read_csv(csv_file_path)

# Connect to the PostgreSQL database
conn = psycopg2.connect(host=DB_HOST, dbname=DB_NAME, user=DB_USER, password=DB_PASS)
cursor = conn.cursor()

# Insert distinct albums into the album table
for album in tracks_df['album'].unique():
    cursor.execute("INSERT INTO album (title) VALUES (%s) ON CONFLICT (title) DO NOTHING;", (album,))

# Commit changes to the database
conn.commit()

# Update track_raw to set album_id
for index, row in tracks_df.iterrows():
    cursor.execute("""
        UPDATE track_raw
        SET album_id = (SELECT id FROM album WHERE title = %s)
        WHERE track = %s;
    """, (row['album'], row['track']))

# Commit changes and close the connection
conn.commit()
cursor.close()
conn.close()
