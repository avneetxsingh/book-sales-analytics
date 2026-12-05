select * from {{ ref('Int_Good_Reads') }} where gr_rating < 0 or gr_rating > 5
