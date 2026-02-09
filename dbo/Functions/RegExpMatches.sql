CREATE FUNCTION [dbo].[RegExpMatches]
(@text NVARCHAR (MAX) NULL, @pattern NVARCHAR (255) NULL)
RETURNS 
     TABLE (
        [Index]  INT            NULL,
        [Length] INT            NULL,
        [Value]  NVARCHAR (255) NULL)
AS
 EXTERNAL NAME [SqlRegularExpressions].[SqlRegularExpressions].[GetMatches]


GO

