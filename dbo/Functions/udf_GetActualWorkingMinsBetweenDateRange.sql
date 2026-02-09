CREATE FUNCTION [dbo].[udf_GetActualWorkingMinsBetweenDateRange] 
/**************************************************************************** 
Name of Author  :   Sandip Patel
Purpose         :   The Purpose to this function is to get time in minutes between given Date range and it considered day wise 8hrs and excluded weekend days. And
					considering a company Timing '9:00:00 AM' to '05:00:00 PM'. Based on this minutes calculation.

--DECLARE @SDT DATETIME = '6/03/2019 10:00:01', @EDT DATETIME =  '6/13/2019 15:00:01' --- Select (7*(8*60)) + 420 + 360
--Select  dbo.UDF_GetWorkDaysRemoveWeekend(@SDT, @EDT) , 
--DATEDIFF(MINUTE, CAST(@SDT AS TIME ),  CAST('05:00:00 PM' AS TIME)),
--DATEDIFF(MINUTE, CAST('9:00:00 AM' AS TIME) ,  CAST(@EDT AS TIME)) 

***************************************************************************************/ 
	   (@SDT DATETIME,
	   @EDT DATETIME) 
RETURNS INT
AS 
BEGIN 
    DECLARE @Mins INT = NULL

Select @Mins  = 
 
  CASE WHEN dbo.UDF_GetWorkDaysRemoveWeekend(@SDT, @EDT)  > 2 THEN 
  (((dbo.UDF_GetWorkDaysRemoveWeekend(@SDT, @EDT) - 2) * (8*60)) + 
			 (CASE WHEN DATEDIFF(MINUTE, CAST(@SDT AS TIME ),  CAST('05:00:00 PM' AS TIME)) > 0		
				    THEN DATEDIFF(MINUTE, CAST(@SDT AS TIME ),  CAST('05:00:00 PM' AS TIME)) ELSE 0 END
				) + 
			 (CASE WHEN DATEDIFF(MINUTE, CAST('9:00:00 AM' AS TIME) ,  CAST(@EDT AS TIME)) > 0 
					   THEN DATEDIFF(MINUTE, CAST('9:00:00 AM' AS TIME) ,  CAST(@EDT AS TIME)) ELSE 0 END))
    WHEN dbo.UDF_GetWorkDaysRemoveWeekend(@SDT, @EDT)  = 2 THEN 
			 (CASE WHEN DATEDIFF(MINUTE, CAST(@SDT AS TIME ),  CAST('05:00:00 PM' AS TIME)) > 0		
				    THEN DATEDIFF(MINUTE, CAST(@SDT AS TIME ),  CAST('05:00:00 PM' AS TIME)) ELSE 0 END
				) +   (CASE WHEN DATEDIFF(MINUTE, CAST('9:00:00 AM' AS TIME) ,  CAST(@EDT AS TIME)) > 0 
					   THEN DATEDIFF(MINUTE, CAST('9:00:00 AM' AS TIME) ,  CAST(@EDT AS TIME)) ELSE 0 END) 
	   ELSE 
			 DATEDIFF(MINUTE, CAST(@SDT AS TIME ),  CAST(@EDT AS TIME))
		  END


    RETURN @Mins 
END

GO

