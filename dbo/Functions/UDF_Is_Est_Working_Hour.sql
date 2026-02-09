CREATE FUNCTION [dbo].[UDF_Is_Est_Working_Hour]() 
--======================================================
--S.NO			Name			 Date				Desc
--1			 Srishti Gaur		19/02/205		   UDF which verifies whether the current time falls within EST working hours.
--=======================================================
RETURNS BIT 
AS  
BEGIN   
DECLARE @EST_Hour INT;  
DECLARE @Result BIT;      
SET @EST_Hour = DATEPART(HOUR, GETUTCDATE() AT TIME ZONE 'UTC' AT TIME ZONE 'Eastern Standard Time');   
IF @EST_Hour BETWEEN 8 AND 19          
SET @Result = 1;    
ELSE         
SET @Result = 0;     
RETURN @Result; 
END;

GO

