
CREATE PROCEDURE [USP_AI_Get_CandidateResume_ByCandidateID]
--==========================================================
-- Author          : Jeevanshu Dua
-- Create date     : Feb 24 2023
-- Description     : Selects ResumeContent from CandidateResume based on CandidateID
-- Parameters      : @CandidateID INT
--==========================================================
-- Change History 
-- SR.No    Changed By        Date         Reason
--==========================================================
    @CandidateID INT
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
        SELECT [ResumeContent] FROM CANDIDATERESUME WITH (NOLOCK) WHERE CANDIDATEID = @CandidateID;
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
    END CATCH;
END;

GO

