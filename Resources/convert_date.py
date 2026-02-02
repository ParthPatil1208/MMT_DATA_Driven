import datetime

def convert_date(date_str):

    try:
        if isinstance(date_str, datetime.datetime):
            dt = date_str
        else:
            date_str = str(date_str).replace("-", "/")
            day, month, year = map(int, date_str.split('/'))
            dt = datetime.datetime(year, month, day)
        return dt.strftime('%a %b %d %Y')
    except Exception as e:
        print(f"Error converting date '{date_str}': {e}")
        return None
