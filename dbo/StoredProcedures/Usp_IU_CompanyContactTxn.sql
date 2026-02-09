
CREATE PROCEDURE [Usp_IU_CompanyContactTxn]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 19-01-2016
-- Description	: Insert or update CompanyContactTxn for individual 
/*
		Parameters	: Exec [Usp_IU_CompanyContactTxn] 
			@CompanyContactTxnID  = 1
			,@AddressID  = 1
			,@CompanyID  = 1
			,@ContactPersonName  = N'Nish Parikh'
			,@OfficeNumber = N'908 704 8843'
			,@Fax  = N'908 253 6550'
			,@Address1 =N'Somerset New Jersey'
			,@ZIPCode =N'08873'
			--,@Address2  =NULL
*/
-- =============================================
	@CompanyContactTxnID INT = 0
	,@AddressID INT = 0
	,@CompanyID INT = 0
	,@ContactPersonName VARCHAR(50) = NULL
	,@OfficeNumber VARCHAR(15) = NULL
	,@Fax VARCHAR(15) = NULL
	,@Address1 VARCHAR(200)=NULL
	,@ZIPCode NVARCHAR(15)=NULL
	,@ZIPCodeID INT = 0
	--,@Address2  VARCHAR(200)=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		
		IF (
				@ZIPCode <> ''
				AND @ZIPCode IS NOT NULL
				AND @CompanyID <> 0
				AND @CompanyID IS NOT NULL
				AND @ContactPersonName <> ''
				AND @ContactPersonName IS NOT NULL
				)
		BEGIN
			 Exec dbo.usp_IU_AddressMaster 
								 @Address1
								,NULL
								,@ZIPCode
								,@ZIPCodeID
								,@AddressID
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
					,CompanyID
					,ContactPersonName
					,OfficeNumber
					,Fax
					)
				VALUES (
					@AddressID
					,@CompanyID
					,RTRIM(LTRIM(@ContactPersonName))
					,@OfficeNumber
					,@Fax
					)

				SET @ID = IDENT_CURRENT('CompanyContactTxn')
			END
			ELSE
			BEGIN
				UPDATE [dbo].CompanyContactTxn
				SET AddressID = @AddressID
					,CompanyID = @CompanyID
					,ContactPersonName = RTRIM(LTRIM(@ContactPersonName))
					,OfficeNumber = @OfficeNumber
					,Fax = @Fax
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

