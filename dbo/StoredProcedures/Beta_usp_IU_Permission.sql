

CREATE PROCEDURE [Beta_usp_IU_Permission]
-- Author		: Haresh Kyada
-- Create date	: 07/16/2017
-- Description	: current this table is not used at any related this is used for dynamic permission for user 
--					need to access action and controller method

-- =============================================
	@PermissionID INT = 0
	,@PermissionDescription VARCHAR(100) = NULL
	,@WebArea VARCHAR(50)=NULL
	,@MenuID int =null	
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@MenuID=0)
			BEGIN
				SET @MenuID=NULL
			END
		IF (@PermissionDescription <> '' AND @PermissionDescription IS NOT NULL)
			BEGIN
				IF(@PermissionID=0)
					BEGIN
						IF (NOT EXISTS (SELECT 1 FROM Permission WITH (NOLOCK) WHERE PermissionDescription = @PermissionDescription))
							BEGIN
								INSERT INTO [dbo].Permission (PermissionDescription,WebArea,MenuID,CompanyID )
									VALUES (@PermissionDescription,@WebArea,@MenuID,@CompanyID )
								SET @ID = IDENT_CURRENT('Permission')
							END
						ELSE
							BEGIN
								SELECT @PermissionID=PermissionID FROM Permission WITH (NOLOCK) 
									WHERE PermissionDescription = @PermissionDescription
								UPDATE [dbo].Permission
									SET PermissionDescription = @PermissionDescription
									,WebArea=@WebArea
									,MenuID=@MenuID
									,CompanyID=@CompanyID
								WHERE PermissionID = @PermissionID
								SET @ID = @PermissionID
							END
						END
				ELSE
					BEGIN
						IF (NOT EXISTS (SELECT 1 FROM Permission WITH (NOLOCK) WHERE PermissionID= @PermissionID))
							BEGIN
								INSERT INTO [dbo].Permission (PermissionDescription,WebArea,MenuID,CompanyID )
									VALUES (@PermissionDescription,@WebArea,@MenuID,@CompanyID )
								SET @ID = IDENT_CURRENT('Permission')
							END
						ELSE
							BEGIN
								UPDATE [dbo].Permission
									SET PermissionDescription = @PermissionDescription
									,WebArea=@WebArea
									,MenuID=@MenuID
									,CompanyID=@CompanyID
								WHERE PermissionID = @PermissionID
								SET @ID = @PermissionID
							END						
					END
			END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO

