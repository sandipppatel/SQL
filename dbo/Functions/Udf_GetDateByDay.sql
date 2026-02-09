

CREATE FUNCTION [dbo].[Udf_GetDateByDay]
(
 @DAY  VARCHAR(10)
)
RETURNS DATETIME
AS
     BEGIN
         DECLARE @I SMALLINT, @RT DATETIME = null
         SET @I = 1;
         WHILE @I <= 7
             BEGIN
                 IF DATENAME(WEEKDAY, DATEADD(D, @I, GETDATE())) = upper(@DAY)
                     SET @RT =  DATEADD(D, @I, GETDATE()-7);
                 SET @I = @I + 1;
             END;
         --RETURN DATEADD(D, @I, GETDATE()-7);
	    return @RT
     END;

GO

