
CREATE PROCEDURE [usp_GetAll_NoisyWords]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 19-04-2018
-- Description	: Get All Record of dbo.NoisyWordMaster
--Parameters	: Exec [usp_GetAll_NoisyWords] 
-- =============================================	
@RequirementID INT = 0,
@TextType INT= 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @excludedWords VARCHAR(MAX);
             SELECT STUFF(
                         (
                             SELECT ','+NoisyWordText
                             FROM
                             (
                                 SELECT NoisyWordText
                                 FROM NoisyWordMaster
                                 UNION
                                 SELECT ClientName AS NoisyWordText
                                 FROM ClientMaster where ClientID <>110 AND IsActive = 1
                             ) X
                             WHERE NOT EXISTS
                             (
                                 SELECT 1
                                 FROM RequirementJobDescOverWriteKeywords
                                 WHERE requirementID = @RequirementID AND TextType=@TextType
                                       AND CHARINDEX(NoisyWordText, OverWriteKeyword) > 0
                             )
                             FOR XML PATH('')
                         ), 1, 1, '') AS words;


             --;WITH excluded AS (
             --SELECT STUFF((SELECT DISTINCT ',' + OverWriteKeyword
             --			FROM RequirementJobDescOverWriteKeywords
             --				WHERE requirementID=46057
             --			FOR XML PATH('')
             --		), 1, 1, '') AS words
             --		)
             --SELECT @excludedWords=words from excluded
             --;WITH tmp AS (
             --		SELECT NoisyWordText			
             --				FROM NoisyWordMaster NW WITH (NOLOCK)			
             --				UNION ALL
             --				SELECT  ClientName FROM ClientMaster WITH (NOLOCK) WHERE IsActive=1
             --)
             --select STUFF((SELECT ',' + NoisyWordText
             --				FROM tmp WHERE  NoisyWordText not in (SELECT DISTINCT data FROM  dbo.Split(@excludedWords,','))
             --				FOR XML PATH('')
             --		), 1, 1, '') AS words
             --;with tmp as (
             --SELECT NoisyWordText			
             --		FROM NoisyWordMaster NW WITH (NOLOCK)			
             --		UNION ALL
             --		select  ClientName from ClientMaster where IsActive=1
             --)
             --select STUFF((SELECT ',' + NoisyWordText
             --		FROM tmp
             --		FOR XML Path('')
             --), 1, 1, '') AS words
		
		
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

