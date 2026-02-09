CREATE FUNCTION [dbo].[udf_IntegerToWords](@Number as SMALLINT ) 
RETURNS VARCHAR(1024) 
AS  
BEGIN 

    DECLARE @Below20 TABLE (ID int identity(0,1),  
    Word varchar(32))  
    INSERT @Below20 (Word) VALUES ( 'Zero'), ('One'),( 'Two' ), ( 'Three'), ( 'Four' ), ( 'Five' ), ( 'Six' ), ( 'Seven' )   

    DECLARE @English varchar(1024) = ( SELECT Case WHEN @Number = 0 THEN ''  WHEN @Number BETWEEN 1 AND 8 THEN (SELECT Word FROM @Below20 WHERE ID=@Number)  ELSE ' INVALID INPUT' END )  
    
   
    RETURN (@English)  
    END

GO

