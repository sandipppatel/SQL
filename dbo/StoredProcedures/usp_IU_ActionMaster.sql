CREATE PROCEDURE [usp_IU_ActionMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 18-01-2016
-- Description	: Insert or update ActionMaster for individual 
-- Parameters	: Exec [Usp_IU_ActionMaster] 1,N'Assessment',N'Assessment',1
-- =============================================
 @ActionID INT=0
,@ActionName VARCHAR(50)= NULL
,@ActionDescription VARCHAR(255) = NULL
,@DisplayOrder INT = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@ActionName<>'' and @ActionName is not null)
		BEGIN
			IF (@ActionID =0 or NOT EXISTS (SELECT 1 FROM ActionMaster WHERE ActionID = @ActionID))
			BEGIN
				INSERT INTO [dbo].ActionMaster (
					ActionName
					,ActionDescription
					,DisplayOrder
					)
				VALUES (
					RTRIM(LTRIM(@ActionName))
					,RTRIM(LTRIM(@ActionDescription))
					,@DisplayOrder
					)

				SET @ID = IDENT_CURRENT('ActionMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ActionMaster
				SET ActionName = RTRIM(LTRIM(@ActionName))
					,ActionDescription = RTRIM(LTRIM(@ActionDescription))
					,DisplayOrder = @DisplayOrder
				WHERE ActionID = @ActionID

				SET @ID = @ActionID
			END
		END
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

