


CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidateAlternatePointOfContact]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@CAPC_LinkID UNIQUEIDENTIFIER = NULL,
@CAPC_ContactName VARCHAR(100) = NULL,
@CAPC_ContactNumber VARCHAR(20) = NULL,
@CAPC_RelationshipOfContact VARCHAR(50) = NULL,
@CompanyID INT =1
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;
		
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID	 AND CompanyID=@CompanyID		
		-- ================================================================================
		--CandidateAlternatePointOfContact
		-- ================================================================================
		IF(@CandidateID>0)
			BEGIN
				IF (@CAPC_LinkID IS NOT NULL)
					BEGIN
						IF NOT EXISTS (SELECT TOP 1	CandidateID
								FROM CandidateAlternatePointOfContact WITH (NOLOCK)
								WHERE CandidateID = @CandidateID)
							BEGIN
								INSERT INTO CandidateAlternatePointOfContact (CompanyID, LinkID, CandidateID, ContactName,		ContactNumber, RelationshipOfContact)
									VALUES (@CompanyID, @CAPC_LinkID, @CandidateID, @CAPC_ContactName, @CAPC_ContactNumber,			@CAPC_RelationshipOfContact);
							END;
						ELSE					
							BEGIN
								UPDATE CandidateAlternatePointOfContact
								SET ContactName = @CAPC_ContactName
								   ,ContactNumber = @CAPC_ContactNumber
								   ,RelationshipOfContact = @CAPC_RelationshipOfContact
								   ,LinkID = @CAPC_LinkID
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

