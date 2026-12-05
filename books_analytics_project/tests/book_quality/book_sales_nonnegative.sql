select * from {{ ref('Int_Sales') }} where volume_sold < 0 or sales_value < 0
