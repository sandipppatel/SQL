


CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidateVoluntaryDisclosureTxn]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL
,@CVDT_LinkID UNIQUEIDENTIFIER  
,@CVDT_DisabilityID INT  
,@CVDT_SupportContactName VARCHAR(50)  
,@CVDT_SupportContactPhone VARCHAR(20)  
,@CVDT_Relationship VARCHAR(50)  
,@CVDT_SupportContactEmail VARCHAR(255)  
,@CVDT_IsAuthorizeToDiscuss BIT  
,@CVDT_VeteranDisclosureID BIT  ,
@CompanyID INT =1    
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID
		-- ================================================================================
		-- Candidate Voluntary Disclosure Transaction
		-- ================================================================================
		IF(@CandidateID>0)
			BEGIN
				IF (@CVDT_LinkID IS NOT NULL)
					BEGIN
						IF NOT EXISTS (SELECT TOP 1	CandidateID
								FROM CandidateVoluntaryDisclosureTxn WITH (NOLOCK)
								WHERE CandidateID = @CandidateID)
							BEGIN
								INSERT INTO CandidateVoluntaryDisclosureTxn (CompanyID, LinkID, CandidateID, DisabilityID,	SupportContactName, SupportContactPhone
								,Relationship, SupportContactEmail, IsAuthorizeToDiscuss, VeteranDisclosureID)
								VALUES (1, @CVDT_LinkID, @CandidateID, @CVDT_DisabilityID, @CVDT_SupportContactName, @CVDT_SupportContactPhone, @CVDT_Relationship, @CVDT_SupportContactEmail, @CVDT_IsAuthorizeToDiscuss, @CVDT_VeteranDisclosureID);

								
							END;
						ELSE					
							BEGIN
								UPDATE CandidateVoluntaryDisclosureTxn
								SET DisabilityID = @CVDT_DisabilityID
								   ,SupportContactName = @CVDT_SupportContactName
								   ,SupportContactPhone = @CVDT_SupportContactPhone
								   ,Relationship = @CVDT_Relationship
								   ,SupportContactEmail = @CVDT_SupportContactEmail
								   ,IsAuthorizeToDiscuss = @CVDT_IsAuthorizeToDiscuss
								   ,VeteranDisclosureID = @CVDT_VeteranDisclosureID
								   ,LinkID = @CVDT_LinkID
								WHERE CandidateID = @CandidateID;
							END;
					END;

				IF (@CVDT_DisabilityID = 1)
					BEGIN
						Update CandidateMaster SET IsRAR = 1 WHERE CandidateID = @CandidateID;
					END;
			END		
	END TRY
	BEGIN CATCH		
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

