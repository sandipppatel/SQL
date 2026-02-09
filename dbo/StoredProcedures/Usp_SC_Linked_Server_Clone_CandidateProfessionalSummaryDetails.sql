
CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidateProfessionalSummaryDetails]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@CPS_LinkID UNIQUEIDENTIFIER = NULL,
@CPS_ResumeSummary VARCHAR(MAX)=NULL,
@CPS_ExecutiveSummary VARCHAR(MAX)=NULL,
@CPS_ManagementSummary VARCHAR(MAX)=NULL,
@CompanyID INT =1  
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID	AND CompanyID=@CompanyID		
		-- ================================================================================
		--CandidateAlternatePointOfContact
		-- ================================================================================
		IF(@CandidateID>0)
			BEGIN
				IF (@CPS_LinkID IS NOT NULL)
					BEGIN
						IF NOT EXISTS (SELECT TOP 1	1
								FROM CandidateProfessionalSummaryDetails WITH (NOLOCK)
								WHERE LinkID = @CPS_LinkID AND CandidateID = @CandidateID )
							BEGIN
								INSERT INTO CandidateProfessionalSummaryDetails (ResumeSummary, ExecutiveSummary,ManagementSummary, CandidateID,LinkID,CompanyID)
									VALUES (@CPS_ResumeSummary, @CPS_ExecutiveSummary, @CPS_ManagementSummary, @CandidateID,@CPS_LinkID,@CompanyID);
							END;
						ELSE					
							BEGIN
								UPDATE CandidateProfessionalSummaryDetails
								SET ResumeSummary = @CPS_ResumeSummary
								   ,ExecutiveSummary = @CPS_ExecutiveSummary
								   ,ManagementSummary = @CPS_ManagementSummary
								WHERE LinkID = @CPS_LinkID AND CandidateID = @CandidateID;
							END;
					END;
			END		
	END TRY
	BEGIN CATCH		
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

