CREATE PROCEDURE [dbo].[USP_AI_RW_DE_CandidateList]     
-- =============================================     
-- Author : Sunil Jadhav     
-- Create date : 01-07-2025    
-- Description : Get candidate list       
-- exec dbo.[USP_AI_RW_DE_CandidateList] 
-- ============================================= 
AS     
BEGIN     
    BEGIN TRY     
        SET NOCOUNT ON;

		SELECT top 500  Cm.CandidateID    
            FROM CandidateMaster CM WIth (NOLOCK)    
			INNER JOIN CandidatePortal CP WIth (NOLOCK)ON CM.CandidateID=CP.CandidateID
            INNER JOIN DisplayCandidateResume DCR WIth (NOLOCK) ON CM.CandidateID=DCR.CandidateID 
            WHERE  LEN([dbo].[Udf_SC_StripHTML](DCR.HTMLResumeContent)) > 50 
			AND CP.PortalNameID=15777


 SET NOCOUNT OFF;     
    END TRY     
    BEGIN CATCH     
        EXEC dbo.uspErrorHandling;     
    END CATCH;     
END

GO

