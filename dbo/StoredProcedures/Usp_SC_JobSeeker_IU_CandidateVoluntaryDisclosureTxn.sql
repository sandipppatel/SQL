

CREATE PROCEDURE [Usp_SC_JobSeeker_IU_CandidateVoluntaryDisclosureTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09 SEPT 2022
-- Description	: Insert or Update CandidateVoluntaryDisclosureTxn
-- =============================================
@CandidateVoluntaryDisclosureTxnID INT=0
,@CandidateID INT=0
,@DisabilityID INT=0
,@SupportContactName VARCHAR(50)=NULL
,@SupportContactPhone VARCHAR(50)=NULL
,@Relationship VARCHAR(50)=NULL
,@SupportContactEmail VARCHAR(255)=NULL
,@IsAuthorizeToDiscuss BIT=0
,@CompanyID INT=1
,@VeteranDisclosureID AS INT = 0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		DECLARE @ID INT=0
		IF (@CandidateID>0 AND @DisabilityID>0 )
			BEGIN
				IF(@CandidateVoluntaryDisclosureTxnID=0)
					BEGIN
						INSERT INTO CandidateVoluntaryDisclosureTxn(CandidateID,DisabilityID,SupportContactName,SupportContactPhone,Relationship,SupportContactEmail,IsAuthorizeToDiscuss,CompanyID, VeteranDisclosureID)
						VALUES(@CandidateID,@DisabilityID,@SupportContactName,@SupportContactPhone,@Relationship,@SupportContactEmail,@IsAuthorizeToDiscuss,@CompanyID, @VeteranDisclosureID)
						SET @ID = IDENT_CURRENT('CandidateVoluntaryDisclosureTxn')
					END
				ELSE
					BEGIN
						UPDATE CandidateVoluntaryDisclosureTxn
						SET DisabilityID=@DisabilityID
							,SupportContactName=@SupportContactName
							,SupportContactPhone=@SupportContactPhone
							,Relationship=@Relationship
							,SupportContactEmail=@SupportContactEmail
							,IsAuthorizeToDiscuss=@IsAuthorizeToDiscuss
							,VeteranDisclosureID = @VeteranDisclosureID
						WHERE CandidateVoluntaryDisclosureTxnID=@CandidateVoluntaryDisclosureTxnID
							AND CandidateID=@CandidateID

							SET @ID = @CandidateVoluntaryDisclosureTxnID;
					END					
			END
		SELECT @ID 
    END TRY
    BEGIN CATCH
       EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

