CREATE PROCEDURE [usp_IU_CategoryMaster]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 18-01-2016
	-- Description	: Insert or update CategoryMaster for individual 
	-- Parameters	: Exec [Usp_IU_CategoryMaster] @CategoryID=1,@CategoryName='IT'
	-- =============================================
	@CategoryID INT=0
	,@CategoryName VARCHAR(100)=null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF(@CategoryName<>'' and @CategoryName IS NOT NULL)
		BEGIN
			IF (@CategoryID=0 OR
					NOT EXISTS (
						SELECT 1
						FROM CategoryMaster
						WHERE CategoryID = @CategoryID
						)
					)
			BEGIN
				INSERT INTO [dbo].CategoryMaster (CategoryName)
				VALUES (RTRIM(LTRIM(@CategoryName)))

				SET @ID = IDENT_CURRENT('CategoryMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].CategoryMaster
				SET CategoryName = RTRIM(LTRIM(@CategoryName))
				WHERE CategoryID = @CategoryID

				SET @ID = @CategoryID
			END
		end
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

