-- =============================================
-- Author:		Suchit Khunt
-- Create date: 19-11-2021
-- Description:	IU Tenant Layout
-- =============================================
CREATE PROCEDURE [Usp_SC_IU_TenantLayout]
@TenantLayoutId AS INT = 0,
@TenantMasterId AS INT = 0,
@HeaderLayoutGridName AS NVARCHAR(128) = '',
@FooterLayoutGridName AS NVARCHAR(128) = '',
@HeaderContent AS NVARCHAR(MAX) = '',
@HeaderNavCss AS NVARCHAR(MAX) = '',
@HeaderNavLightCss AS NVARCHAR(MAX) = '',
@HeaderNavDarkCss AS NVARCHAR(MAX) = '',
@FooterContent AS NVARCHAR(MAX) = '',
@FooterCss AS NVARCHAR(MAX) = '',
@FooterLightCss AS NVARCHAR(MAX) = '',
@FooterDarkCss AS NVARCHAR(MAX) = '',
@UserId AS int = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	IF NOT EXISTS (SELECT TOP 1 * FROM TenantLayout TL WITH(NOLOCK) WHERE TL.TenantMasterId = @TenantMasterId)
	BEGIN
		BEGIN TRANSACTION;
			INSERT INTO [dbo].[TenantLayout]
				([TenantMasterId]
				,[HeaderLayoutGridName]
				,[FooterLayoutGridName]
				,[HeaderContent]
				,[HeaderNavCss]
				,[HeaderNavLightCss]
				,[HeaderNavDarkCss]
				,[FooterContent]
				,[FooterCss]
				,[FooterLightCss]
				,[FooterDarkCss]
				,[CreatedBy]
				,[CreatedDate])
			VALUES
				(@TenantMasterId
				,@HeaderLayoutGridName
				,@FooterLayoutGridName
				,@HeaderContent
				,@HeaderNavCss
				,@HeaderNavLightCss
				,@HeaderNavDarkCss
				,@FooterContent
				,@FooterCss
				,@FooterLightCss
				,@FooterDarkCss
				,@UserId
				,GETDATE())
		SET @TenantLayoutId = IDENT_CURRENT('TenantLayout');
		COMMIT TRANSACTION;
	END;
	ELSE
	BEGIN
		BEGIN TRANSACTION;
		UPDATE [dbo].[TenantLayout]
			SET [HeaderLayoutGridName] = @HeaderLayoutGridName
			   ,[FooterLayoutGridName] = @FooterLayoutGridName
			   ,[HeaderContent] = @HeaderContent
			   ,[HeaderNavCss] = @HeaderNavCss
			   ,[HeaderNavLightCss] = @HeaderNavLightCss
			   ,[HeaderNavDarkCss] = @HeaderNavDarkCss
			   ,[FooterContent] = @FooterContent
			   ,[FooterCss] = @FooterCss
			   ,[FooterLightCss] = @FooterLightCss
			   ,[FooterDarkCss] = @FooterDarkCss
			   ,[UpdatedBy] = @UserId
			   ,[UpdatedDate] = GETDATE()
		WHERE TenantMasterId = @TenantMasterId
		COMMIT TRANSACTION;
	END;

	SELECT @TenantLayoutId;	
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

