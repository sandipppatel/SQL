
CREATE PROCEDURE [Usp_IU_TenantSectionTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 14-07-2021
-- =============================================
@TenantSectionTxnId AS INT = 0,
@TenantMasterId AS INT = 0,
@ClientMenuId AS INT = 0,
@SectionName AS nvarchar(128) = '',
@SectionContent AS nvarchar(max) = '',
@InternalStyle AS nvarchar(max) = NULL,
@InternalScript AS nvarchar(max) = NULL,
@ExternalStyle AS nvarchar(max) = NULL,
@ExternalScript AS nvarchar(max) = NULL,
@SortIndex AS tinyint = 0,
@IsDynamicDataLoad AS BIT = 0,
@TenantDataSectionMasterId AS INT = 0 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	IF NOT EXISTS (SELECT TOP 1 * FROM TenantSectionTxn TST WITH(NOLOCK) WHERE TST.TenantSectionTxnId = @TenantSectionTxnId)
	BEGIN
		BEGIN TRANSACTION;
			INSERT INTO [dbo].[TenantSectionTxn]
           ([TenantMasterId]
           ,[ClientMenuId]
		   ,[TenantDataSectionMasterId]
           ,[SectionName]
           ,[SectionContent]
		   ,[InternalStyle]
		   ,[InternalScript]
           ,[ExternalStyle]
		   ,[ExternalScript]
		   ,[IsDynamicDataLoad]
           ,[SortIndex])
     VALUES
           (@TenantMasterId
           ,@ClientMenuId
		   ,@TenantDataSectionMasterId
           ,@SectionName
           ,@SectionContent
		   ,@InternalStyle
		   ,@InternalScript
           ,@ExternalStyle
		   ,@ExternalScript
		   ,@IsDynamicDataLoad
           ,@SortIndex)
		COMMIT TRANSACTION; 
		SET @TenantSectionTxnId = IDENT_CURRENT('TenantSectionTxn');
	END;
	ELSE
	BEGIN
		BEGIN TRANSACTION;
		UPDATE [dbo].[TenantSectionTxn]
   SET [TenantMasterId] = @TenantMasterId
      ,[ClientMenuId] = @ClientMenuId
	  ,[TenantDataSectionMasterId] = @TenantDataSectionMasterId
      ,[SectionName] = @SectionName
      ,[SectionContent] = @SectionContent
	  ,[InternalStyle] = @InternalStyle
	  ,[InternalScript] = @InternalScript
	  ,[ExternalStyle] = @ExternalStyle
      ,[ExternalScript] = @ExternalScript
	  ,[IsDynamicDataLoad] = @IsDynamicDataLoad
      ,[SortIndex] = @SortIndex
 WHERE TenantSectionTxnId = @TenantSectionTxnId
		COMMIT TRANSACTION;
	END;
	SELECT @TenantSectionTxnId;	
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

