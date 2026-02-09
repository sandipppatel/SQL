CREATE PROCEDURE [dbo].[usp_SC_IU_ClientMaster]
-- =============================================
-- Author: HARESH KYADA
-- Create date	:05/02/2022
-- Description	: Insert or update ClientMaster for individual
/*
SR No.	Date		Ticket	Name		Description
1		04-12-2025	NA		Karan Shah	Add validation for clientName
*/
-- =============================================
	@ClientID INT = 0
	,@ClientName VARCHAR(100) = NULL
	,@Email VARCHAR(255) = NULL
	,@Mobile VARCHAR(20) = NULL	
	,@IsActive BIT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		DECLARE @ClientAccountTypeID INT=1 --Rangam Consultants Inc.
			,@CompanyID TINYINT=1
			,@IsSubmissionConfirmationRequired BIT=1
			,@CreatedOrModifiedBy INT=55 --auto generated
			,@IsTwoStepEnableForUser BIT=0
			,@PriorityCategoryID INT=NULL
			,@IndustryLevel varchar(200)=''
			,@IsDisplayCareerPage BIT = 0
			,@ClientWebsiteText VARCHAR(100) = NULL
			,@ClientPortalID INT=NULL
			,@Category Varchar(100)=NULL
			,@Office VARCHAR(20) = NULL
			,@Fax VARCHAR(20) = NULL	
			,@ZIPCodeID INT=NULL
			,@ShortName varchar(10)=NULL
			,@CoolingOffPeriod INT=0
			,@DrugTestCheckUrl VARCHAR(255)=NULL
			,@BackGroundCheckUrl VARCHAR(255)=NULL
			,@MSPMasterID INT=NULL
			,@EntrancePhotoFile VARBINARY(MAX)=NULL
			,@EntrancePhotoName VARCHAR(300)=NULL
			,@EntrancePhotoType VARCHAR(255)=NULL
		IF @Mobile  IS NOT NULL
			BEGIN
				SET @Mobile=REPLACE(@Mobile,'-','')
			END
		IF @Office IS NOT  NULL
			BEGIN
				SET @Office=REPLACE(@Office,'-','')
			END
		IF @Fax IS NOT  NULL
			BEGIN
				SET @Fax=REPLACE(@Fax,'-','')
			END
		IF @PriorityCategoryID=0
			BEGIN
				SET @PriorityCategoryID=NULL
			END


		 SET @ClientName = LTRIM(RTRIM(@ClientName));


		 IF @ClientName LIKE '%[^A-Za-z0-9 ]%'
		   BEGIN
		   Select 'ClientName contains invalid characters'
			-- RAISERROR('ClientName contains invalid characters.', 16, 1);
		   RETURN;
		   END

		DECLARE @SPClientID INT=0
		IF EXISTS(SELECT 1 FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID)
			BEGIN
				SELECT @SPClientID=ClientID FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID
				UPDATE ClientMaster SET ClientName=@ClientName
					,IsActive=@IsActive 
					,Email=@Email
					,Mobile=@Mobile
				WHERE ClientID=@SPClientID
			END
		ELSE
			BEGIN
				IF(@ClientName <> '' AND @ClientName IS NOT NULL)
					BEGIN
						INSERT INTO [dbo].ClientMaster (
							ClientName
							,Email
							,Mobile
							,Office
							,Fax
							,IsDisplayCareerPage
							,IsActive
							,ClientAccountTypeID
							,IsSubmissionConfirmationRequired
							,CoolingOffPeriod
							,DrugTestCheckUrl
							,BackGroundCheckUrl
							,CreatedBy
							,CreatedDate
							,ClientPortalID
							,MSPMasterID
							,CompanyID
							,Category
							,EntranceFile
							,EntranceFileName
							,EntranceFileType
							,ShortName
							,IsTwoStepEnableForUser
							,IndustryLevel
							,PriorityCategoryID
							)
						VALUES (
							RTRIM(LTRIM(@ClientName))
							,RTRIM(LTRIM(LOWER(@Email)))
							,@Mobile
							,@Office
							,@Fax
							,@IsDisplayCareerPage
							,@IsActive
							,@ClientAccountTypeID
							,@IsSubmissionConfirmationRequired
							,@CoolingOffPeriod
							,@DrugTestCheckUrl
							,@BackGroundCheckUrl
							,@CreatedOrModifiedBy
							,GETDATE()
							,@ClientPortalID
							,@MSPMasterID
							,@CompanyID
							,@Category
							,@EntrancePhotoFile
							,@EntrancePhotoName
							,@EntrancePhotoType
							,@ShortName
							,@IsTwoStepEnableForUser
							,@IndustryLevel
							,@PriorityCategoryID
							)
						SET @SPClientID = IDENT_CURRENT('ClientMaster')							
						IF(@SPClientID >0)
							BEGIN
								INSERT INTO ClientAtsTxn(ClientID,MappingClientID,CompanyID)
								VALUES(@SPClientID,@ClientID,@CompanyID)								
							END			
						
					END
			END

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

