
CREATE PROCEDURE [Usp_IU_VendorMaster]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 18-Jan-16
	-- Description	: Insert or Update of dbo.VendorMaster
	--Parameters	: Exec [Usp_IU_VendorMaster] 
	-- =============================================
	 @VendorID INT = 0
	,@VendorName VARCHAR(100)=NULL
	,@OrganizationName VARCHAR(100)=NULL
	,@Email VARCHAR(255)=NULL
	,@IsSubContractor BIT=0
	,@IsActive BIT=0
	,@VendorTypeID INT =0
	,@CompanyID INT =0
	,@IsBlackListed BIT=0
	,@Mobile VARCHAR(20)=NULL
	,@Office VARCHAR(20)=NULL
	,@Fax VARCHAR(20)=NULL
	,@IsSubscribed BIT=0
	,@CreatedOrModifiedBy INT =0
	,@VendorWebsiteText VARCHAR(255)=NULL
	,@VendorTINumber INT=0
	,@VendorAliasText VARCHAR(200)=NULL
	,@Location VARCHAR(200)=NULL
	,@ZIPCode VARCHAR(15)=NULL
	,@ZIPCodeID INT = 0 
	,@SubContractor VARCHAR(1000)=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF(@VendorAliasText='')
			BEGIN
				SET @VendorAliasText=NULL
			END
		
		IF(@VendorWebsiteText='')
			BEGIN
				SET @VendorWebsiteText=NULL
			END

		IF(@VendorTINumber=0)
			BEGIN
				SET @VendorTINumber=NULL
			END

		IF @Mobile  IS NOT NULL OR @Mobile<>''
			BEGIN
				SET @Mobile=REPLACE(@Mobile,'-','')
			END
		IF @Office IS NOT  NULL OR @Office<>''
			BEGIN
				SET @Office=REPLACE(@Office,'-','')
			END
		IF @Fax IS NOT  NULL OR @Fax<>''
			BEGIN
				SET @Fax=REPLACE(@Fax,'-','')
			END

		IF NOT EXISTS(SELECT 1 FROM VendorMaster WITH(NOLOCK) WHERE VendorID=@VendorID)
			BEGIN
				INSERT INTO VendorMaster(VendorName
							,OrganizationName
							,Email
							,IsSubContractor
							,IsActive
							,VendorTypeID
							,CompanyID
							,IsBlackListed
							,Mobile
							,Office
							,Fax
							,IsSubscribed
							,CreatedBy
							,CreatedDate
							)
						VALUES( @VendorName
								,@OrganizationName
								,@Email
								,@IsSubContractor
								,@IsActive
								,@VendorTypeID
								,1
								,@IsBlackListed
								,@Mobile
								,@Office
								,@Fax
								,@IsSubscribed
								,@CreatedOrModifiedBy
								,GETDATE())
				SET @VendorID=IDENT_CURRENT('VendorMaster')
			END
		ELSE
			BEGIN
				UPDATE  VendorMaster SET VendorName=@VendorName
							,OrganizationName=@OrganizationName
							,Email=@Email
							,IsSubContractor=@IsSubContractor
							,IsActive=@IsActive
							,VendorTypeID=@VendorTypeID
							,CompanyID=1
							,IsBlackListed=@IsBlackListed
							,Mobile=@Mobile
							,Office=@Office
							,Fax=@Fax
							,IsSubscribed=@IsSubscribed
							,ModifiedBy=@CreatedOrModifiedBy
							,ModifiedDate=GETDATE()
						WHERE VendorID=@VendorID
			END
		IF @VendorID<>0
			BEGIN
				IF(@VendorAliasText IS NOT NULL)
					BEGIN
						IF NOT EXISTS(SELECT  1 FROM VendorAliasName WITH(NOLOCK) WHERE VendorID=@VendorID)
							BEGIN
								INSERT INTO VendorAliasName(VendorAliasText,VendorID)
									VALUES(@VendorAliasText,@VendorID)
							END
						ELSE
							BEGIN
								UPDATE VendorAliasName SET VendorAliasText=@VendorAliasText
								WHERE VendorID=@VendorID
							END
					END
				ELSE
					BEGIN
						DELETE VendorAliasName WHERE VendorID=@VendorID
					END

				IF(@VendorWebsiteText IS NOT NULL)
					BEGIN
						IF( NOT EXISTS(SELECT  1 FROM VendorWebsite WITH(NOLOCK) WHERE VendorID=@VendorID))
							BEGIN
								INSERT INTO VendorWebsite(VendorWebsiteText,VendorID)
									VALUES(@VendorWebsiteText,@VendorID)
							END
						ELSE
							BEGIN
								UPDATE VendorWebsite SET VendorWebsiteText=@VendorWebsiteText
								WHERE VendorID=@VendorID
							END
					END
				ELSE
					BEGIN
						DELETE VendorWebsite WHERE VendorID=@VendorID
					END

				IF(@VendorTINumber IS NOT NULL)
					BEGIN
						IF NOT EXISTS(SELECT  1 FROM VendorTIN WITH(NOLOCK) WHERE  VendorID=@VendorID)
							BEGIN
								INSERT INTO VendorTIN(VendorTINumber,VendorID)
									VALUES(@VendorTINumber,@VendorID)
							END
						ELSE
							BEGIN
								UPDATE VendorTIN SET VendorTINumber=@VendorTINumber
								WHERE VendorID=@VendorID
							END
					END
				ELSE
					BEGIN
						DELETE VendorTIN WHERE VendorID=@VendorID
					END

				

				DECLARE @AID int=NULL, @AddressID int = 0
				SELECT @AddressID = isnull(AddressID,0)  from dbo.VendorAddressTxn WITH (NOLOCK) WHERE  VendorID= @VendorID
				 --add/update addressmaster

				 IF((@Location IS NOT NULL OR @Location<>'') AND (@ZIPCode IS NOT NULL OR @ZIPCode<>''))
					BEGIN
							 EXEC dbo.usp_IU_AddressMaster 
								 @Location
								,NULL
								,@ZIPCode
								,@ZIPCodeID
								,@AddressID
								,@AID output

						IF (@AddressID = 0 or @AddressID is null)
							BEGIN
								SET @AddressID = @AID
							END
						IF(@AddressID<>0 and @AddressID is not null and NOT EXISTS(SELECT 1 FROM VendorAddressTxn WITH (NOLOCK) WHERE  VendorID= @VendorID))
							BEGIN
									DELETE VendorAddressTxn WHERE VendorID= @VendorID
								
									INSERT INTO VendorAddressTxn(AddressID,VendorID) 
									VALUES(@AddressID,@VendorID)
							END
					END
				ELSE
					BEGIN
						IF(@AddressID<>0 )
							BEGIN
								DELETE VendorAddressTxn WHERE VendorID= @VendorID
								DELETE [dbo].[AddressMaster] WHERE AddressID = @AddressID 
							END
					END
					
				

				EXEC Usp_IU_VendorMaster_Subcontractor @VendorID,@SubContractor

				select @AddressID

			END
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

