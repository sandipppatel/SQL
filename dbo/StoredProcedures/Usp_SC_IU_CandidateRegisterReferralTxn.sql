

CREATE PROCEDURE  [Usp_SC_IU_CandidateRegisterReferralTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 22-10-2022
-- Description:	IU CandidateRegisterReferralTxn
-- =============================================
@CandidateRegisterReferralTxnID AS INT = 0
,@CandidateID AS INT = 0 
,@RegisterReferralMasterID AS INT = 0 
,@OtherReferral AS NVARCHAR(500) = NULL
,@ReferralName AS NVARCHAR(500) = NULL 
,@ReferralSocialMediaMasterID AS INT = NULL
,@OtherReferralSocialMedia AS NVARCHAR(500) = NULL 
,@ReferralJobFairMasterID AS INT = NULL
,@OtherReferralJobFair AS NVARCHAR(500) = NULL 
,@ReferralJobBoardMasterID AS INT = NULL
,@OtherReferralJobBoard AS NVARCHAR(500) = NULL 
,@SupportProviderName AS NVARCHAR(500) = NULL 
,@UniversityName AS NVARCHAR(500) = NULL 
,@EmployerName AS NVARCHAR(500) = NULL 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY 
		 IF NOT EXISTS (SELECT TOP 1 * FROM CandidateRegisterReferralTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID)
		 BEGIN
			INSERT INTO [dbo].[CandidateRegisterReferralTxn]
			       ([CandidateID]
			       ,[RegisterReferralMasterID]
			       ,[OtherReferral]
			       ,[ReferralName]
			       ,[ReferralSocialMediaMasterID]
			       ,[OtherReferralSocialMedia]
			       ,[ReferralJobFairMasterID]
			       ,[OtherReferralJobFair]
			       ,[ReferralJobBoardMasterID]
			       ,[OtherReferralJobBoard]
			       ,[SupportProviderName]
			       ,[UniversityName]
			       ,[EmployerName])
			 VALUES
			       (@CandidateID
			       ,@RegisterReferralMasterID
			       ,@OtherReferral
			       ,@ReferralName
			       ,@ReferralSocialMediaMasterID
			       ,@OtherReferralSocialMedia
			       ,@ReferralJobFairMasterID
			       ,@OtherReferralJobFair
			       ,@ReferralJobBoardMasterID
			       ,@OtherReferralJobBoard
			       ,@SupportProviderName
			       ,@UniversityName
			       ,@EmployerName)
				 END;
		 ELSE
		 BEGIN
			UPDATE [dbo].[CandidateRegisterReferralTxn]
			  SET [CandidateID] = @CandidateID 
			     ,[RegisterReferralMasterID] = @RegisterReferralMasterID 
			     ,[OtherReferral] = @OtherReferral 
			     ,[ReferralName] = @ReferralName 
			     ,[ReferralSocialMediaMasterID] = @ReferralSocialMediaMasterID 
			     ,[OtherReferralSocialMedia] = @OtherReferralSocialMedia 
			     ,[ReferralJobFairMasterID] = @ReferralJobFairMasterID 
			     ,[OtherReferralJobFair] = @OtherReferralJobFair 
			     ,[ReferralJobBoardMasterID] = @ReferralJobBoardMasterID 
			     ,[OtherReferralJobBoard] = @OtherReferralJobBoard 
			     ,[SupportProviderName] = @SupportProviderName 
			     ,[UniversityName] = @UniversityName 
			     ,[EmployerName] = @EmployerName 
			WHERE CandidateID = @CandidateID
		 END;

		 SELECT @CandidateID;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

