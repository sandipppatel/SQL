CREATE PROCEDURE [USP_Get_AI_CandidatesWithoutCategory]
--==========================================================
-- Author          : Jeevanshu Dua
-- Create date     : Feb 24 2023
-- Description     : Get CanidateID for CandidateCategory
-- Parameters      : EXEC [USP_Get_AI_CandidatesWithoutCategory]
--==========================================================

AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

        SELECT TOP 50000 [CandidateID] 
        FROM [DisplayCandidateResume] WITH(NOLOCK) 
        WHERE [CandidateID] NOT IN (SELECT [CandidateID] FROM CANDIDATECATEGORY WITH(NOLOCK));
        
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
    END CATCH;
END

GO

