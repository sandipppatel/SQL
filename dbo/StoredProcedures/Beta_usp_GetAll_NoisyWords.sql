


CREATE PROCEDURE [Beta_usp_GetAll_NoisyWords]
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
                                 FROM ClientMaster where ClientID not in (110,249) AND IsActive = 1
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
             
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

