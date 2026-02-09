CREATE FUNCTION [dbo].[udf_DurationToMinutes]
(
    @Duration varchar(10)
)
RETURNS int
AS
Begin
Declare @min int
	Select @min = 
			CASE When  CHARINDEX('.',@Duration,0)>=1 then
						CAST(SUBSTRING(@Duration,0,CHARINDEX('.',@Duration,0)) as int) * 60 
				When  CHARINDEX('.',@Duration,0) <= 0 then
						(CAST(@Duration as int) * 60 )
				END
			+  CASE When  CHARINDEX('.',@Duration,0)>=1 then  
					CASE When LEN(SUBSTRING(@Duration,CHARINDEX('.',@Duration,0)+1,2)) = 1 then
						Cast((SUBSTRING(@Duration,CHARINDEX('.',@Duration,0)+1,2)+'0') as int)
					Else 
						Cast(SUBSTRING(@Duration,CHARINDEX('.',@Duration,0)+1,2) as int)
					End
				ELSE
				  0	
			    END	
			    
	
			 
	return @min		    
			    
END

GO

