




CREATE PROCEDURE [Usp_IU_InterviewDetail]
/*
Author		: Sandip Patel
Created On	: 03/21/2016
Description	: Insert Records into Iterview DEtail Table.
Parameters	:
			EXEC  [dbo].[Usp_IU_InterviewDetail]
				//Will provide you param soon		
*/
	 @InterviewDetailID int = 0
	,@InterviewID int = 0
	,@ClientHiringManagerID int = NULL
	,@InterviewAppeal int = 0
	,@InterviewType int = 0
	,@InterviewDateTime Datetime = NULL -- check for Not Null
	,@InterviewResultID int = 0

	--Interview Dress Code	
	,@DressCode varchar(100) = NULL

	--Interview Notes	
	,@Notes varchar(max) = NULL

	--FeedbackFromCandidate	
	,@CandidateFeedbackDescription varchar(max) = NULL

	--FeedbackFromClient	
	,@ClientFeedbackDescription varchar(max) = NULL

	--InterviewPhoneTxn	
	--,@OtherPhoneNumber varchar(15) = NULL
	,@PhoneNumber varchar(15) = NULL -- Check for not null
	,@PhoneTypeID int = 0

	--InterviewLocation	
	,@AddressID int = 0 

	--InterviewReferenceDocument
	,@RefDocumentFile varbinary(max) 
	,@RefDocumentName varchar(300) 
	,@RefDocumentType varchar(255)
	,@UserID int = 0
AS 
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON;
		DECLARE @ID INT = 0 
 
	if @ClientHiringManagerID=0
		set @ClientHiringManagerID=null
	if @PhoneTypeID=0
		set @PhoneTypeID=null
	if @AddressID=0
		set @AddressID=null

				IF(NOT EXISTS (SELECT 1 
								FROM dbo.InterviewDetail with (nolock)
									WHERE InterviewDetailID  = @InterviewDetailID )) 
				BEGIN
					IF (@InterviewDateTime IS NOT NULL)
						BEGIN
							INSERT INTO [dbo].InterviewDetail
							(
								InterviewID,
								ClientHiringManagerID,
								InterviewAppeal,
								InterviewType,
								InterviewDateTime,
								DressCode,
								Notes,
								ClientFeedbackDescription,
								CandidateFeedbackDescription,
								InterviewResultID,
								RefDocumentFile,
								RefDocumentName,
								RefDocumentType,
								PhoneNumber,
								PhoneTypeID, 
								AddressID,
								UserID
							)
							VALUES
							(
								@InterviewID,
								@ClientHiringManagerID,
								@InterviewAppeal,
								@InterviewType,
								@InterviewDateTime,
								@DressCode,
								@Notes,
								@ClientFeedbackDescription,
								@CandidateFeedbackDescription,
								@InterviewResultID,
								@RefDocumentFile,
								@RefDocumentName,
								@RefDocumentType,
								@PhoneNumber,
								@PhoneTypeID,
								@AddressID,
								@UserID
							)
						 
						-- SET @ID = IDENT_CURRENT('InterviewDetail')
						END
					END
				ELSE
					BEGIN
						UPDATE InterviewDetail
						   SET [InterviewID] = @InterviewID
							  ,[ClientHiringManagerID] = @ClientHiringManagerID
							  ,[InterviewAppeal] = @InterviewAppeal
							  ,[InterviewType] = @InterviewType
							  ,[InterviewDateTime] = @InterviewDateTime 
							  ,[DressCode] = @DressCode 
							  ,[Notes] = @Notes
							  ,[ClientFeedbackDescription] = @ClientFeedbackDescription
							  ,[CandidateFeedbackDescription] = @CandidateFeedbackDescription
							  ,[InterviewResultID] = @InterviewResultID
							  ,[RefDocumentFile] = @RefDocumentFile 
							  ,[RefDocumentName] = @RefDocumentName 
							  ,[RefDocumentType] = @RefDocumentType 
							  ,[PhoneNumber] = @PhoneNumber 
							  ,[PhoneTypeID] = @PhoneTypeID
							  ,[AddressID] = @AddressID
							  ,[UserID] = @UserID
						 WHERE   InterviewDetailID  = @InterviewDetailID 
						 
						 --SET @ID = @InterviewDetailID 
					END 
	 
			--Select @ID
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

