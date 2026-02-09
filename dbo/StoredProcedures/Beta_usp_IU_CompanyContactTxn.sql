CREATE PROCEDURE [Beta_usp_IU_CompanyContactTxn]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 09/12/2017
-- Description	: Insert or update CompanyContactTxn for individual 
-- =============================================
	@CompanyContactTxnID INT = 0
	,@AddressID INT = 0
	,@CompanyID TINYINT = 0
	,@ContactPersonName VARCHAR(50) = NULL
	,@OfficeNumber VARCHAR(15) = NULL
	,@Fax VARCHAR(15) = NULL
	,@Address1 VARCHAR(200)=NULL
	,@ZIPCode VARCHAR(20)=NULL	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		
		IF @OfficeNumber IS NOT  NULL
			BEGIN
				SET @OfficeNumber=REPLACE(@OfficeNumber,'-','')
			END
		IF @Fax IS NOT  NULL
			BEGIN
				SET @Fax=REPLACE(@Fax,'-','')
			END
	
		
		IF (
				@ZIPCode <> ''
				AND @ZIPCode IS NOT NULL
				AND @CompanyID <> 0
				AND @CompanyID IS NOT NULL
				AND @ContactPersonName <> ''
				AND @ContactPersonName IS NOT NULL
				)
		BEGIN
			 Exec dbo.Beta_usp_IU_AddressMaster 
								 @Address1
								,NULL
								,@ZIPCode
								
								,@AddressID
								,@CompanyID
								,@ID OUTPUT
				Set @AddressID=@ID 

				
			IF (@CompanyContactTxnID=0 
				OR NOT EXISTS (
						SELECT 1
						FROM CompanyContactTxn WITH (NOLOCK)
						WHERE CompanyContactTxnID = @CompanyContactTxnID
						)
					)
				BEGIN
					INSERT INTO [dbo].CompanyContactTxn (
						AddressID
						,ContactPersonName
						,OfficeNumber
						,Fax
						,CompanyID
						)
					VALUES (
						@AddressID
						,RTRIM(LTRIM(@ContactPersonName))
						,@OfficeNumber
						,@Fax
						,@CompanyID
						)

					SET @ID = IDENT_CURRENT('CompanyContactTxn')
				END
			ELSE
				BEGIN
					UPDATE [dbo].CompanyContactTxn
					SET AddressID = @AddressID
						,ContactPersonName = RTRIM(LTRIM(@ContactPersonName))
						,OfficeNumber = @OfficeNumber
						,Fax = @Fax
						,CompanyID=@CompanyID
					WHERE CompanyContactTxnID = @CompanyContactTxnID

					SET @ID = @CompanyContactTxnID
				END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

