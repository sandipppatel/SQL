CREATE PROCEDURE [Beta_usp_IU_OffBoardingChecklist]
-- =============================================
-- Author:		Sweta Rana	
-- Create date:	23/07/2019
-- Description:	To insert Offboarding checklist details

-- Updated By : Sweta Rana
-- Date : 6-12-2019
--  Desc : Added new Paramter TerminationOfBenefits to table OffBoardingChecklistTxn
-- =============================================
-- Add the parameters for the stored procedure here
@OffBoardingChecklistTxnID INT=0,
@ContractorTerminationRequestID INT=0,
@IsExitInterview INT=0,
@IsLaptopCollected INT=0,
@IsCellphoneCollected INT=0,
@IsOtherItemsCollected INT=0,
@IsBatchIDCollected INT=0,
@IsSobCollected INT=0,
@IsBelongingCollected INT=0,
@IsKTDone INT=0,
@IsSystemAdminUpdated INT=0,
@IsMailboxAcessRevoked INT=0,
@IsRemoveFromWorkplace INT=0,
@IsRemoveFromWhatsapp INT=0,
@IsPasswordChanged INT=0,
@UserID INT=0,
@CompanyID TINYINT=0,
@IschecklistApproved BIT=0,
@TerminationOfBenefits INT=0,
@ATTACH Beta_OffBoarding_AttachmentType READONLY,
@CandidateBelongings Beta_CandidateBelongingType READONLY
AS
BEGIN
	BEGIN TRY
				
		SET NOCOUNT ON

		DECLARE @ID INT=0
		BEGIN

		IF(@OffBoardingChecklistTxnID=0)
		BEGIN
			SELECT @OffBoardingChecklistTxnID=OffBoardingChecklistTxnID  from 
			OffBoardingChecklistTxn WITH(NOLOCK) WHERE ContractorTerminationRequestID=@ContractorTerminationRequestID
			AND CompanyID=@CompanyID
		END


		IF(@OffBoardingChecklistTxnID=0 AND NOT EXISTS(SELECT 1 FROM OffBoardingChecklistTxn WITH(NOLOCK) WHERE ContractorTerminationRequestID=@ContractorTerminationRequestID  AND CompanyID=@CompanyID ))

		BEGIN
			INSERT INTO [dbo].[OffBoardingChecklistTxn]
           ([ContractorTerminationRequestID]
           ,[IsExitInterview]
           ,[IsLaptopCollected]
           ,[IsCellphoneCollected]
           ,[IsOtherItemsCollected]
           ,[IsBatchIDCollected]
           ,[IsSobCollected]
           ,[IsBelongingCollected]
           ,[IsKTDone]
           ,[IsSystemAdminUpdated]
           ,[IsMailboxAcessRevoked]
           ,[IsRemoveFromWorkplace]
           ,[IsRemoveFromWhatsapp]
           ,[IsPasswordChanged]
           ,[CreatedDate]
           ,[CreatedBy]
           ,[CompanyID]
		 ,[IsChecklistApproved]
		 ,[TerminationOfBenefits])
		   
		   VALUES(
		   @ContractorTerminationRequestID ,
		   @IsExitInterview ,
		   @IsLaptopCollected ,
		   @IsCellphoneCollected ,
		   @IsOtherItemsCollected ,
		   @IsBatchIDCollected ,
		   @IsSobCollected ,
		   @IsBelongingCollected,
		   @IsKTDone,
		   @IsSystemAdminUpdated,
		   @IsMailboxAcessRevoked ,
		   @IsRemoveFromWorkplace, 
		   @IsRemoveFromWhatsapp ,
		   @IsPasswordChanged ,
		   GETDATE(),
		   @UserID,
		   @CompanyID,
		   @IschecklistApproved,
		   @TerminationOfBenefits)

			SET @ID=IDENT_CURRENT('OffBoardingChecklistTxn')

		   END
		   ELSE
				BEGIN
					UPDATE [dbo].[OffBoardingChecklistTxn]
			   SET [ContractorTerminationRequestID] = @ContractorTerminationRequestID
				  ,[IsExitInterview] = @IsExitInterview
				  ,[IsLaptopCollected] = @IsLaptopCollected
				  ,[IsCellphoneCollected] = @IsCellphoneCollected
				  ,[IsOtherItemsCollected] = @IsOtherItemsCollected
				  ,[IsBatchIDCollected] = @IsBatchIDCollected
				  ,[IsSobCollected] = @IsSobCollected
				  ,[IsBelongingCollected] = @IsBelongingCollected
				  ,[IsKTDone] = @IsKTDone
				  ,[IsSystemAdminUpdated] = @IsSystemAdminUpdated
				  ,[IsMailboxAcessRevoked] = @IsMailboxAcessRevoked
				  ,[IsRemoveFromWorkplace] = @IsRemoveFromWorkplace
				  ,[IsRemoveFromWhatsapp] = @IsRemoveFromWhatsapp
				  ,[IsPasswordChanged] = @IsPasswordChanged
				  ,[ModifiedDate] = getdate()
				  ,[ModifiedBy] = @UserID
				  ,[CompanyID] = CompanyID
				  ,[IsChecklistApproved]=@IschecklistApproved
				  ,[TerminationOfBenefits]=@TerminationOfBenefits
			 WHERE ContractorTerminationRequestID=@ContractorTerminationRequestID 
			 AND CompanyID=@CompanyID
			 AND OffBoardingChecklistTxnID=@OffBoardingChecklistTxnID
					SET @ID=@OffBoardingChecklistTxnID
				END
		END
			IF (@ID > 0) 
				BEGIN
					--Insert Attachment
					INSERT INTO [dbo].[OffBoardingChecklistAttachment]
           ([OffBoardingChecklistTxnID]
           ,[AttachmentName]
           ,[AttachedDocument]
           ,[DocumentExtension]
           ,[DocumentType]
           ,[IsKT]
           ,[CreatedModifiedDate]
           ,[CompanyID])
			SELECT @ID,
					   RTRIM(LTRIM(AttachmentName)),
					   AttachedDocument,
					   RTRIM(LTRIM(DocumentExtension)),
					   RTRIM(LTRIM(DocumentType)),
					   IsKT,
					   getdate(),
					   @CompanyID
					   
			FROM @ATTACH

			IF EXISTS(SELECT 1 FROM CandiateOffBoardBeloging WITH(NOLOCK) WHERE OffBoardingChecklistTxnID=@OffBoardingChecklistTxnID)
			BEGIN
				DELETE FROM CandiateOffBoardBeloging WHERE  OffBoardingChecklistTxnID=@OffBoardingChecklistTxnID

					
			END
			-- Insert Candidate Belonging
				INSERT INTO [dbo].[CandiateOffBoardBeloging]
					([OffBoardingChecklistTxnID]
					,[BelongingName]
					,[CreatedDate]
					,[CompanyID])
					SELECT @ID, 
					RTRIM(LTRIM(BelongingText)),
					getdate(),
					@CompanyID
			   FROM @CandidateBelongings
		   
		    SELECT @ID	
	END
	SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

