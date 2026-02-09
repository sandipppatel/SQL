CREATE FUNCTION [dbo].[CandidateSplit]
(
 @strCSVString nvarchar(2000),
 @Delimiter nvarchar(5),
 @CID int
)  
RETURNS @Result TABLE (ColumnValue NVARCHAR(100),CandidateID int) 
AS  
BEGIN
  ;WITH CTE(Start, [Stop]) AS
 (
   SELECT  1, CHARINDEX(@Delimiter , @strCSVString )
   UNION ALL
   SELECT  [Stop] + 1, CHARINDEX(@Delimiter, @strCSVString, [Stop] + 1)
   FROM CTE
   WHERE [Stop] > 0
 )
 INSERT INTO @Result
 SELECT  SUBSTRING(@strCSVString , Start, CASE WHEN stop > 0 THEN [Stop] - Start ELSE 4000 END) AS StringValue,@CID
 FROM CTE
 
 RETURN
END

GO

