



CREATE FUNCTION [dbo].[udf_MakeORString](
@SearchString varchar(4000) 
)
RETURNS VARCHAR(4000)
AS
BEGIN
	DECLARE @str VARCHAR(4000),@SS VARCHAR(4000) = ''

	 SELECT @SS = @SS + ' OR (' + [dbo].[udf_MakeAndString](LTRIM(RTRIM(Convert(varchar(4000), DATA)))) + ')' FROM   dbo.Split(Replace(@SearchString,' OR ',',') ,',')  
	 SELECT @str =   Replace(Replace(Replace(RIGHT(@SS,LEN(@SS)-4),'""','"'),'"""','"'),'" "','"') 
 
  	Return @str
END

GO

