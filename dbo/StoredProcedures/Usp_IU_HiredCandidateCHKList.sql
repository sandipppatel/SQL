CREATE PROCEDURE [Usp_IU_HiredCandidateCHKList]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 18-01-2016
-- Description	: Insert/update Usp_IU_HiredCandidateCHKList
-- Parameters	: Exec [Usp_IU_HiredCandidateCHKList] 
-- =============================================
 @EmploymentOATXNID	INT=0
 ,@IsLoginCreated  BIT =0
 ,@IsFieldGlass  BIT =0
 ,@IsEverified  BIT =0
 ,@IsInsured  BIT =0
 ,@IsID  BIT =0
 ,@IsChecked  BIT =0
 ,@StartDate DATETIME=NULL
 ,@EndDate  DATETIME=NULL
 ,@Comment VARCHAR(1000)=NULL
 ,@EmailBoardingComment VARCHAR(300)=NULL
 ,@ClientID INT=0
 ,@ContractTypeID INT=0
 ,@CreatedOrModifiedBy INT=0
 ,@DocumentATTACH ClientHiringDocumentAttachmentType READONLY
	
	
AS
BEGIN
	BEGIN TRY
	
	SET NOCOUNT ON;

	
	 IF (@EmploymentOATXNID<>0)
		BEGIN
			IF(NOT EXISTS (SELECT 1 FROM dbo.[HiredCandidateCHKList] WITH (NOLOCK) WHERE  EmploymentOATXNID = @EmploymentOATXNID)) 
				BEGIN   ------------  Insert 
						INSERT INTO [dbo].[HiredCandidateCHKList]
							   (StartDate
								,EndDate
								,Comment
								,IsLoginCreated
								,IsFieldGlass
								,IsChecked
								,IsInsured
								,IsEverified
								,IsID
								,EmailBoardingComment
								,EmploymentOATXNID)
						 VALUES
							   (@StartDate,
							   @EndDate, 
							   @Comment,
							   @IsLoginCreated, 
							   @IsFieldGlass,
							   @IsChecked, 
							   @IsInsured,
							   @IsEverified,
							   @IsID, 
							   @EmailBoardingComment, 
							   @EmploymentOATXNID)
				END
			ELSE
				BEGIN
						UPDATE [dbo].[HiredCandidateCHKList]
						   SET 
								StartDate=@StartDate
								,EndDate=@EndDate
								,Comment=@Comment
								,IsLoginCreated=@IsLoginCreated
								,IsFieldGlass=@IsFieldGlass
								,IsChecked=@IsChecked
								,IsInsured=@IsInsured
								,IsEverified=@IsEverified
								,IsID=@IsID
								,EmailBoardingComment=@EmailBoardingComment
								
						 WHERE EmploymentOATXNID = @EmploymentOATXNID
				END

		 INSERT INTO [dbo].ClientHiringDocument
								(	ClientID
									,ContractTypeID
									,IsDocumentVerified
									,HiringDocumentName
									,HiringDocument
									,HiringDocumentLabel
									,DocumentExtension
									,DocumentType
									,ClientDocumentOnContractID
									,EmploymentOATXNID
									,CreatedBy
									,ModifiedBy
								)  
								SELECT @ClientID
									   ,@ContractTypeID
									   ,0
									   ,HiringDocumentName
									   ,HiringDocument
									   ,HiringDocumentLabel
									   ,DocumentExtension
									   ,DocumentType
									   ,NULL
									   ,@EmploymentOATXNID
									   ,@CreatedOrModifiedBy
									   ,@CreatedOrModifiedBy
								  FROM  @DocumentATTACH;


		END				
			
		 
     SELECT @EmploymentOATXNID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

