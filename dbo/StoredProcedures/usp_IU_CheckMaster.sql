

CREATE PROCEDURE [usp_IU_CheckMaster]
-- =============================================
-- Author		: Nehal T
-- Create date	: 08/24/2017
-- Description	: Insert or update CheckMaster for individual 
-- Parameters	: Exec [Usp_IU_CheckMaster] 1,N'Academic', 1078
-- =============================================
 @CheckID INT=0
,@Checks VARCHAR(MAX)= ''
,@CreatedOrModifiedBy INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@Checks<>'' and @Checks is not null)
		BEGIN
			IF (@CheckID =0 or NOT EXISTS (SELECT 1 FROM CheckMaster WHERE CheckID = @CheckID))
			BEGIN
				INSERT INTO [dbo].CheckMaster (
					Checks
					,[CreatedBy]
					,[CreatedDate]
					,[ModifiedBy]
					,[ModifiedDate]
					)
				VALUES (
					RTRIM(LTRIM(@Checks))
					,@CreatedOrModifiedBy
					,GETDATE()
					,NULL
					,GETDATE())

				SET @ID = IDENT_CURRENT('CheckMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].CheckMaster
				SET Checks = RTRIM(LTRIM(@Checks))
					,[ModifiedBy] = @CreatedOrModifiedBy
					,[ModifiedDate]	= GETDATE()
				WHERE CheckID = @CheckID

				SET @ID = @CheckID
			END
		END
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

