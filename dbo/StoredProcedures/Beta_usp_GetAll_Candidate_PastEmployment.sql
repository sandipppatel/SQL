CREATE PROCEDURE [Beta_usp_GetAll_Candidate_PastEmployment] 
--	Author		     :	Haresh Kyada
--	Created ON.	:	25/09/2018
--	Description	:	past Employment for individual candidate
@CompanyID TINYINT = 0 
,@CandidateID INT = 0 
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
			SELECT  cpe.CandidatePastEmploymentID
				,cpe.EmployerName
				,cpe.StartDate
				,cpe.EndDate
				,cpe.Comments
				,cpe.Location
				,cpe.JobTitle
				,cpe.CandidateID
				,cpe.PastEmploymentDescription as CandidatePasteEmploymentDesc
			FROM CandidatePastEmployment cpe WITH (NOLOCK)
			WHERE cpe.CandidateID=@CandidateID AND CompanyID=@CompanyID		
				AND IsActive = 1
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

