


CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidateMiscellaneousLinksTxn]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@CM_LinkID UNIQUEIDENTIFIER = NULL,
@WebLink VARCHAR(500)=NULL,
@CompanyID INT =1   
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;
	
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID
		-- ================================================================================
		-- Candidate Travel
		-- ================================================================================
		IF(@CandidateID>0)
			BEGIN
				IF (@CM_LinkID IS NOT NULL)
					BEGIN
						IF NOT EXISTS (SELECT TOP 1	CandidateID
							FROM CandidateMiscellaneousLinksTxn WITH (NOLOCK)
							WHERE CandidateID = @CandidateID)
							BEGIN
								INSERT INTO CandidateMiscellaneousLinksTxn (CompanyID, LinkID, CandidateID, WebLink)
								VALUES (@CompanyID, @CM_LinkID, @CandidateID, @WebLink);
							END;
						ELSE					
							BEGIN
								UPDATE CandidateMiscellaneousLinksTxn
								SET WebLink = @WebLink								   
								   ,LinkID = @CM_LinkID
								WHERE CandidateID = @CandidateID;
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

