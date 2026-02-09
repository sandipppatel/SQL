CREATE PROCEDURE [usp_IU_EmailFolderMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Insert/update dbo.EmailFolderMaster
-- Parameters	: Exec [usp_IU_EmailFolderMaster]  1,'Talent Match','~/Images/Talent.gif',4,1
-- Select * from EmailFolderMaster
-- =============================================
-- Parameters for EmailFolderMaster Table   
 @EmailFolderID int =0 
,@EmailFolderName varchar(255) = NULL
,@FolderImagePath varchar(max) = NULL
,@DisplayOrderOnScreen int = 0
,@CompanyID int = 1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @ID INT
	
			/* ----- Insert into dbo.EmailFolderMaster  Table    ---- */
			IF( 
				NOT EXISTS 
					(
						SELECT 1 
						FROM dbo.EmailFolderMaster WITH(NOLOCK)
						WHERE EmailFolderID = @EmailFolderID
					)
				) 
				BEGIN   ------------  Insert 
						INSERT INTO [dbo].[EmailFolderMaster]
							 ([EmailFolderName],FolderImagePath,DisplayOrderOnScreen,CompanyID )
						 VALUES( RTRIM(LTRIM(@EmailFolderName)),RTRIM(LTRIM(@FolderImagePath)),@DisplayOrderOnScreen,@CompanyID )
						
						SET @ID = IDENT_CURRENT('EmailFolderMaster')
							   
				END
			ELSE
				BEGIN
							UPDATE [dbo].[EmailFolderMaster]
							   SET EmailFolderName =  RTRIM(LTRIM(@EmailFolderName))
								  ,FolderImagePath = RTRIM(LTRIM(@FolderImagePath))
								  ,DisplayOrderOnScreen = @DisplayOrderOnScreen
								  ,CompanyID = @CompanyID
							 WHERE EmailFolderID= @EmailFolderID
							 
							 SET @ID = @EmailFolderID
				END	
     
			SELECT @ID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
			 SELECT 0
		END CATCH;
END

GO

