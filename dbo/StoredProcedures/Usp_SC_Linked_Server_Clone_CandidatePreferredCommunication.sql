


CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidatePreferredCommunication]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@CPC_LinkID UNIQUEIDENTIFIER = NULL,
@CPC_IsEmail BIT = NULL,
@CPC_IsPhone BIT = NULL,
@CPC_IsOther BIT = NULL,
@CPC_OtherText VARCHAR(50) = NULL,
@CPC_AlternativeContactInfo VARCHAR(100) = NULL,
@CPC_IsSMS BIT = NULL,
@CompanyID INT =1  
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;

		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID	 AND CompanyID=@CompanyID
		-- ================================================================================
		--CandidatePreferredCommunication
		-- ================================================================================
		IF(@CandidateID>0)
			BEGIN
				IF (@CPC_LinkID IS NOT NULL)
					BEGIN
						IF NOT EXISTS (SELECT TOP 1	CandidateID
								FROM CandidatePreferredCommunication WITH (NOLOCK)
								WHERE CandidateID = @CandidateID)
							BEGIN
								INSERT INTO CandidatePreferredCommunication (LinkID, CandidateID, IsEmail, IsPhone, IsOther,	OtherText,AlternativeContactInfo, IsSMS)
								VALUES (@CPC_LinkID, @CandidateID, @CPC_IsEmail, @CPC_IsPhone, @CPC_IsOther, @CPC_OtherText,	@CPC_AlternativeContactInfo, @CPC_IsSMS);
							END;
						ELSE					
							BEGIN
								UPDATE CandidatePreferredCommunication
								SET IsEmail = @CPC_IsEmail
								   ,IsPhone = @CPC_IsPhone
								   ,IsOther = @CPC_IsOther
								   ,OtherText = @CPC_OtherText
								   ,AlternativeContactInfo = @CPC_AlternativeContactInfo
								   ,IsSMS = @CPC_IsSMS
								   ,LinkID = @CPC_LinkID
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

