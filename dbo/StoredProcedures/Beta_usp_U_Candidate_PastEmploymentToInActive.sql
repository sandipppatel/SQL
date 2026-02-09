CREATE PROCEDURE [Beta_usp_U_Candidate_PastEmploymentToInActive]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 8-11-2020
--Desc : Set Old candidate paste employment to IsActive=0 
--change done for Auto format resume, when New resume is parsed with Rchilli 
-- =============================================
@CandidateID INT=0,
@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @ID INT=0

	UPDATE CandidatePastEmployment  SET ISActive=0 WHERE CandidateID=@CandidateID AND CompanyID=@CompanyID
	
	SET  @ID=IDENT_CURRENT('CANDIDATEPASTEMPLOYMENT')

END TRY       
		BEGIN CATCH
			EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

