

CREATE PROCEDURE [Beta_usp_IU_MenuMaster]
	-- =============================================
	-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
	@MenuID INT=0
	,@ParentID INT=0
	,@MenuTitle VARCHAR(100)=null
	,@Description VARCHAR(250)=null
	,@ResourceKey VARCHAR(250)=null
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF ( @MenuID=0
				OR	NOT EXISTS (
						SELECT 1
						FROM MenuMaster
						WHERE MenuID = @MenuID
						)
					)
			BEGIN
				Insert Into MenuMaster(ParentID,MenuTitle,Description,ResourceKey,CompanyID )
				VALUES (@ParentID,@MenuTitle,@Description,@ResourceKey,@CompanyID  )

				SET @ID = IDENT_CURRENT('MenuMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].MenuMaster
				SET 
					ParentID=@ParentID
					,MenuTitle = @MenuTitle
					,Description = @Description
					,ResourceKey=@ResourceKey
					,CompanyID=@CompanyID
				WHERE MenuID = @MenuID

				SET @ID = @MenuID
			END
		
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

