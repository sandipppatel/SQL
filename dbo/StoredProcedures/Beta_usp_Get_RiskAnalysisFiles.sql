
CREATE PROCEDURE [Beta_usp_Get_RiskAnalysisFiles]
-- =============================================
-- Author: Riyaz 
-- Create date	: 05-18-2016
-- Description	: Get files for RiskAnalysis
-- =============================================
  @RiskAnalyisFileTxnID  INT = 0

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@RiskAnalyisFileTxnID <> 0)
                 BEGIN
                     SELECT 
						RiskAnalyisFileTxnID
						,RiskAnalyisID
						,FileName
						,FileType
						,FileExtension
						,FileContent
                     FROM RiskAnalysisFileTxn WITH (nolock)
                     WHERE RiskAnalyisFileTxnID = @RiskAnalyisFileTxnID
                 END;
         
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

