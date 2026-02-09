CREATE PROCEDURE [Beta_usp_Career_IU_MediaGalleryFile]

-- =============================================
-- Author:		Shailesh Desai
-- Create date: 15-12-2022
-- Description:	Generate Verification Code
-- Beta_usp_Career_IU_CandidateTwoFactorAuthentication 6446,003456
-- =============================================
@FileText  varchar(255) = NULL
,@FileName  varchar(255) = NULL
,@FileFullPath  varchar(255) = NULL
,@CreatedBy  INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY		
		
			INSERT [dbo].[MediaGalleryMaster](FileText,FileName,FileFullPath,CreatedBy)
			VALUES(@FileText,@FileName,@FileFullPath,@CreatedBy)
		
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

