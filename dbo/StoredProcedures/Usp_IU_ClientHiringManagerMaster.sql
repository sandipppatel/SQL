
CREATE PROCEDURE [Usp_IU_ClientHiringManagerMaster]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: Insert or update ClientHiringManagerMaster for individual 
	/*Parameters	: Exec [Usp_IU_ClientHiringManagerMaster] 
*/
	-- =============================================
	@ClientHiringManagerID INT = 0
	,@ClientHiringManagerName VARCHAR(100) = NULL
	,@ClientID INT = 0
	,@DepartmentID INT =null
	,@Title VARCHAR(100) = ''
	,@Email VARCHAR(255) = NULL
	,@Phone VARCHAR(15) = NULL
	,@Fax VARCHAR(15) = NULL
	,@Extension VARCHAR(5) = NULL
	,@CreatedOrModifiedBy INT = 0	
	,@Location VARCHAR(200)=NULL
	,@ZIPCode VARCHAR(15)=NULL
	,@ZIPCodeID INT = 0
	,@IsActive BIT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF @Phone IS NOT  NULL
		BEGIN
			SET @Phone=REPLACE(@Phone,'-','')
		END

		IF @Fax IS NOT  NULL
		BEGIN
			SET @Fax=REPLACE(@Fax,'-','')
		END

		IF (
				@ClientHiringManagerName <> ''
				AND @ClientHiringManagerName IS NOT NULL
				AND @ClientID <> 0
				AND @ClientID IS NOT NULL	
				AND @Title IS NOT NULL	
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM ClientHiringManagerMaster WITH (NOLOCK)
						WHERE ClientHiringManagerID = @ClientHiringManagerID
						)
					)
			BEGIN
				INSERT INTO [dbo].ClientHiringManagerMaster (
					ClientHiringManagerName
					,ClientID
					,DepartmentID
					,Title
					,Email
					,Phone
					,Fax
					,Extension
					,IsActive
					,CreatedBy
					,CreatedDate					
					)
				VALUES (
					@ClientHiringManagerName
					,@ClientID
					,@DepartmentID
					,@Title
					,@Email
					,@Phone
					,@Fax
					,@Extension
					,@IsActive
					,@CreatedOrModifiedBy
					,GETDATE()
					)

				SET @ID = IDENT_CURRENT('ClientHiringManagerMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ClientHiringManagerMaster
				SET ClientHiringManagerName = @ClientHiringManagerName
					,ClientID = @ClientID
					,DepartmentID = @DepartmentID
					,Title = @Title
					,Email = @Email
					,Phone = @Phone
					,Fax = @Fax
					,Extension = @Extension
					,IsActive = @IsActive
					,ModifiedBy = @CreatedOrModifiedBy
					,ModifiedDate = GETDATE()
				WHERE ClientHiringManagerID = @ClientHiringManagerID

				SET @ID = @ClientHiringManagerID
			END

			IF(@ID<>0)
				BEGIN
					DECLARE @AID int=NULL, @AddressID int = 0
					SELECT @AddressID = isnull(AddressID,0)  from dbo.ClientHiringManagerContactTxn WITH (NOLOCK) WHERE  ClientHiringManagerID=@ID
					 --add/update addressmaster
					IF(@ZIPCode<>'' AND @ZIPCode IS NOT NULL)
						BEGIN
							EXEC dbo.usp_IU_AddressMaster @Location,NULL,@ZIPCode,@ZIPCodeID,@AddressID,@AID output
						
							IF (@AddressID = 0 or @AddressID is  null)
								BEGIN
									SET @AddressID = @AID
								END
							IF(NOT EXISTS(SELECT 1 FROM ClientHiringManagerContactTxn WITH (NOLOCK) WHERE  ClientHiringManagerID= @ID))
								BEGIN
									INSERT INTO ClientHiringManagerContactTxn(AddressID,ClientHiringManagerID) 
										VALUES(@AddressID,@ID)
								END
						END
					ELSE
						BEGIN
							DELETE FROM ClientHiringManagerContactTxn WHERE ClientHiringManagerID=@ClientHiringManagerID
							DELETE FROM AddressMaster WHERE AddressID=@AddressID
						END
				END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

