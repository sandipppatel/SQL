CREATE PROCEDURE [Beta_Usp_Career_IU_SIACWS_TshirtOrder]
-- =============================================
-- Author : Apeksha Patel
-- Create date : 07-July-2020
-- Description : Insert/update SIACWS2020 Tshirt Order 
-- EXEC [Beta_Usp_Career_IU_SIACWS_TshirtOrder]
-- =============================================
@SiacwsTshirtOrderMasterID INT          = 0,
@MediaMasterID				  INT          = 0,
@Name                      VARCHAR(250) = NULL,
@Email                     VARCHAR(255) = NULL,
@Size                      VARCHAR(5)   = NULL,
@Color                     VARCHAR(10)  = NULL,
@Phone                     VARCHAR(15)  = NULL,
@Address                   VARCHAR(200) = NULL,
@ZIPCode                   NVARCHAR(30) = NULL,
@Organization              VARCHAR(150) = NULL,
@CityName                  VARCHAR(100) = NULL,
@StateName                 VARCHAR(100) = NULL,
@SecondName                VARCHAR(250) = NULL,
@SecondEmail               VARCHAR(255) = NULL,
@SecondSize                VARCHAR(5)   = NULL,
@SecondColor               VARCHAR(10)  = NULL,
@SecondPhone               VARCHAR(15)  = NULL,
@SecondAddress             VARCHAR(200) = NULL,
@SecondZIPCode             NVARCHAR(30) = NULL,
@SecondOrganization        VARCHAR(150) = NULL,
@SecondCityName            VARCHAR(100) = NULL,
@SecondStateName           VARCHAR(100) = NULL,
@ComplimentaryGiftOptions  VARCHAR(100) = NULL,
@FirstName  VARCHAR(100) = NULL,
@LastName VARCHAR(100) = NULL,
@SecondFirstName VARCHAR(100) = NULL,
@SecondLastName VARCHAR(100) = NULL,
@SecondComplimentaryGiftOptions  VARCHAR(100) = NULL,
@TenantMasterId INT = 0
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             IF(NOT EXISTS
               (
                   SELECT 1
                   FROM SiaCwsTshirtOrderMaster WITH (NOLOCK)
                   WHERE SiaCwsTshirtOrderMasterID = @SiacwsTshirtOrderMasterID
               ))
                 BEGIN
                     INSERT INTO [dbo].[SiaCwsTshirtOrderMaster]
                     (Name,
                      Email,
                      Phone,
                      Size,
                      Address,
                      ZIPCode,
                      CreatedDate,
                      Organization,
                      Color,
				  IsActive,
                      CityName,
                      StateName,
				  MedimasterID,
				  ComplimentaryGiftOptions,
					FirstName,
					LastName,
					TenantMasterId
                     )
                     VALUES
                     (RTRIM(LTRIM(@Name)),
                      RTRIM(LTRIM(LOWER(@Email))),
                      @Phone,
                      @Size,
                      RTRIM(LTRIM(@Address)),
                      @ZIPCode,
                      GETDATE(),
                      RTRIM(LTRIM(@Organization)),
                      @Color,
				  1,
                      RTRIM(LTRIM(@CityName)),
                      RTRIM(LTRIM(@StateName)),
				  @MediaMasterID,
				  @ComplimentaryGiftOptions,
					@FirstName,
					@LastName,
					@TenantMasterId
                     );
                     SET @ID = IDENT_CURRENT('[SiaCwsTshirtOrderMaster]');
                 END;
             IF(@ID > 0
                AND @SecondEmail IS NOT NULL
                AND @SecondName IS NOT NULL)
                 BEGIN
                     INSERT INTO [dbo].[SiaCwsTshirtOrderTxn]
                     (SiacwsTshirtOrderMasterID,
                      Name,
                      Email,
                      Phone,
                      Size,
                      Address,
                      ZIPCode,
                      Organization,
                      Color,
           CityName,
                      StateName,
					  ComplimentaryGiftOptions,
					  FirstName,
					  LastName
                     )
                     VALUES
                     (@ID,
                      RTRIM(LTRIM(@SecondName)),
                      RTRIM(LTRIM(LOWER(@SecondEmail))),
                      @SecondPhone,
                      @SecondSize,
                      RTRIM(LTRIM(@SecondAddress)),
                      @SecondZIPCode,
                      @SecondOrganization,
                      @SecondColor,
                      RTRIM(LTRIM(@SecondCityName)),
                      RTRIM(LTRIM(@SecondStateName)),
					  @SecondComplimentaryGiftOptions,
					  @SecondFirstName,
					  @SecondLastName
                     );
            END;
             --ELSE
             --BEGIN
             --UPDATE [dbo].[SIAEventContactMaster]
             --                           SET
             --                               FirstName = @FirstName,
             --                               LastName = @LastName,
             --                               Email = @Email,
             --                               Mobile = @Mobile,
             --				   SIAEventMoreAbout = @SIAEventMoreAbout,
             --				   ModifiedDate = GETDATE()
             --                     WHERE SIAEventContactMasterID = @SIAEventContactMasterID
             --                      SET @ID = @SIAEventContactMasterID;
             --END;	
             SELECT @ID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

