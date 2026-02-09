



CREATE FUNCTION [dbo].[udf_MakeAndString](
@SearchString varchar(4000) 
)
RETURNS VARCHAR(4000)
AS
BEGIN
	DECLARE @str VARCHAR(4000),@SS VARCHAR(4000) = ''

	 SELECT @SS = @SS + ' AND "' + LTRIM(RTRIM(Convert(varchar(4000), DATA))) + '"' FROM   dbo.Split(Replace(@SearchString,' AND ',',') ,',')  
	 SELECT @str =   Replace(Replace(Replace(RIGHT(@SS,LEN(@SS)-5),'""','"'),'"""','"'),'" "','"') 
 
  	Return @str
END

GO

