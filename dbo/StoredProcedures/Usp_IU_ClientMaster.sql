CREATE PROCEDURE [dbo].[Usp_IU_ClientMaster]
-- =============================================
-- Author: HARESH KYADA
-- Create date	: 22-Jan-16
-- Description	: Insert or update ClientMaster for individual 

--Updated By : Haresh Kyada
--Desc	: Add BusinessDevelopmentManagerID and TeamLeadID on clientholding Table param
/*
	Parameters	: Exec [Usp_IU_ClientMaster] 
*/
/*
SR No.	Date		Ticket	Name		Description
1		04-12-2025	NA		Karan Shah	Add validation for clientName
*/
-- =============================================
	@ClientID INT = 0
	,@ClientName VARCHAR(100) = NULL
	,@Email VARCHAR(255) = NULL
	,@Mobile VARCHAR(20) = NULL
	,@Office VARCHAR(20) = NULL
	,@Fax VARCHAR(20) = NULL
	,@IsDisplayCareerPage BIT = 0
	,@IsActive BIT = 0
	,@ClientAccountTypeID INT = 0
	,@IsSubmissionConfirmationRequired BIT = 0
	,@CoolingOffPeriod INT = 0
	,@DrugTestCheckUrl VARCHAR(MAX) = NULL
	,@BackGroundCheckUrl VARCHAR(MAX) = NULL
	,@CreatedOrModifiedBy INT = 0
	,@Location VARCHAR(200)=NULL
	,@ZIPCode VARCHAR(15)=NULL
	,@ZIPCodeID INT = 0
	,@ClientWebsiteText VARCHAR(100) = NULL
	,@ResourceCoordinatorID INT = 0
	,@AccountManagerID INT = 0
	,@TeamLeadID INT=0
	,@BusinessDevelopmentManagerID INT=0
	,@ClientCRAEmail VARCHAR(255) = NULL
	,@ClientPortalID INT=0
	,@MSPMasterID INT=0
	,@RangamCareID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT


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

		SET @ClientName = LTRIM(RTRIM(@ClientName));


		IF @ClientName LIKE '%[^A-Za-z0-9 ]%'
		 BEGIN
		 Select 'ClientName contains invalid characters'
		 -- RAISERROR('ClientName contains invalid characters.', 16, 1);
		 RETURN;
		 END
		
		IF (@ClientName <> '' AND @ClientName IS NOT NULL AND @ClientAccountTypeID<>0 AND @ClientAccountTypeID IS NOT NULL)
		BEGIN
			IF (NOT EXISTS (SELECT 1 FROM ClientMaster WITH (NOLOCK)
							WHERE ClientID = @ClientID))
			BEGIN
				INSERT INTO [dbo].ClientMaster (
					ClientName
					,CompanyID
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
					)
				VALUES (
					RTRIM(LTRIM(@ClientName))
					,1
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
					)

				SET @ClientID = IDENT_CURRENT('ClientMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ClientMaster
				SET ClientName = RTRIM(LTRIM(@ClientName))
					,Email = RTRIM(LTRIM(LOWER(@Email)))
					,Mobile = @Mobile
					,Office = @Office
					,Fax = @Fax
					,IsDisplayCareerPage = @IsDisplayCareerPage
					,IsActive = @IsActive
					,ClientAccountTypeID = @ClientAccountTypeID
					,IsSubmissionConfirmationRequired = @IsSubmissionConfirmationRequired
					,CoolingOffPeriod = @CoolingOffPeriod
					,DrugTestCheckUrl=@DrugTestCheckUrl
					,BackGroundCheckUrl = @BackGroundCheckUrl
					,ModifiedBy = @CreatedOrModifiedBy
					,ModifiedDate = GETDATE()
					,ClientPortalID = @ClientPortalID
					,MSPMasterID = @MSPMasterID
				WHERE ClientID = @ClientID

				SET @ClientID = @ClientID
			END
		END

		IF(@ClientID<>0)
			BEGIN

				--CLIENT ADDRESS

				DECLARE @AID int=NULL, @AddressID int = 0
				SELECT @AddressID = isnull(AddressID,0)  from dbo.ClientAddressTxn WITH (NOLOCK) WHERE  ClientID= @ClientID
				 --add/update addressmaster
				IF(@ZIPCode<>'' AND @ZIPCode IS NOT NULL)
					BEGIN
						EXEC dbo.usp_IU_AddressMaster @Location,NULL,@ZIPCode,@ZIPCodeID,@AddressID,@AID output
						
						IF (@AddressID = 0 OR @AddressID IS  NULL)
							BEGIN
								SET @AddressID = @AID
							END
						IF(NOT EXISTS(SELECT 1 FROM ClientAddressTxn WITH (NOLOCK) WHERE  ClientID= @ClientID))
							BEGIN
								INSERT INTO ClientAddressTxn(AddressID,ClientID) 
									VALUES(@AddressID,@ClientID)
							END
					END
				ELSE
					BEGIN
						DELETE FROM ClientAddressTxn WHERE ClientID=@ClientID
						DELETE FROM AddressMaster WHERE AddressID=@AddressID
					END
				
					
				--CLIENT WEBSITE TEXT
				IF (@ClientWebsiteText <> '' AND @ClientWebsiteText IS NOT NULL )
					BEGIN
						IF (NOT EXISTS (SELECT 1 FROM ClientWebsite WITH (NOLOCK) WHERE ClientID = @ClientID))
							BEGIN
								INSERT INTO [dbo].ClientWebsite (ClientWebsiteText,ClientID)
								VALUES (@ClientWebsiteText,@ClientID)
							END
						ELSE
							BEGIN
								UPDATE [dbo].ClientWebsite
								SET ClientWebsiteText = @ClientWebsiteText									
								WHERE  ClientID= @ClientID
							END
					END
				ELSE
					BEGIN
						DELETE FROM ClientWebsite WHERE ClientID=@ClientID
					END

				--CLIENT HOLDING
				IF(@ResourceCoordinatorID=0)
					BEGIN
						SET @ResourceCoordinatorID=NULL
					END
				IF(@AccountManagerID=0)
					BEGIN
						SET @AccountManagerID=NULL
					END
				IF(@TeamLeadID=0)
					BEGIN
						SET @TeamLeadID=NULL
					END
				IF(@BusinessDevelopmentManagerID=0)
					BEGIN
						SET @BusinessDevelopmentManagerID=NULL
					END
				IF(@RangamCareID=0)
					BEGIN
						SET @RangamCareID=NULL
					END					
				declare @isInsert int=0
				set @isInsert=isnull(@ResourceCoordinatorID,isnull(@AccountManagerID,isnull(@TeamLeadID,isnull(@BusinessDevelopmentManagerID,isnull(@RangamCareID,0)))))	
				IF(@isInsert<>0)
					BEGIN
						IF (NOT EXISTS (SELECT 1 FROM ClientHolding WITH (NOLOCK) WHERE ClientID = @ClientID))
							BEGIN
								INSERT INTO [dbo].ClientHolding (AccountManagerID,ResourceCoordinatorID,TeamLeadID,BusinessDevelopmentManagerID,RangamCareID,ClientID)
									VALUES (@AccountManagerID,@ResourceCoordinatorID,@TeamLeadID,@BusinessDevelopmentManagerID,@RangamCareID,@ClientID)										
							END
						ELSE
							BEGIN
								UPDATE [dbo].ClientHolding
								SET AccountManagerID = @AccountManagerID
									,ResourceCoordinatorID=@ResourceCoordinatorID
									,TeamLeadID=@TeamLeadID
									,BusinessDevelopmentManagerID=@BusinessDevelopmentManagerID
									,RangamCareID = @RangamCareID
								WHERE  ClientID= @ClientID								
							END
					END
				ELSE
					BEGIN

						DELETE FROM ClientHolding WHERE ClientID=@ClientID

					END
				--CLIENT CRA
				IF (@ClientCRAEmail <> '' AND @ClientCRAEmail IS NOT NULL )
					BEGIN
						IF (NOT EXISTS (SELECT 1 FROM ClientCRA WITH (NOLOCK) WHERE ClientID = @ClientID))
							BEGIN
								INSERT INTO [dbo].ClientCRA (ClientCRAEmail,ClientID)
								VALUES (@ClientCRAEmail,@ClientID)
							END
						ELSE
							BEGIN
								UPDATE [dbo].ClientCRA
								SET ClientCRAEmail = @ClientCRAEmail
								WHERE  ClientID= @ClientID
							END
					END
				ELSE
					BEGIN
						DELETE FROM ClientCRA WHERE ClientID=@ClientID
					END
			END
		

		SELECT @ClientID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

