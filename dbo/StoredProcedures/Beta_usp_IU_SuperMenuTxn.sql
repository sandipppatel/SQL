CREATE PROCEDURE [Beta_usp_IU_SuperMenuTxn]
	-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 10/21/2020	
-- =============================================
@MenuID INT=0
,@MenuActionID INT=0
,@PermissionID INT=0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=0
		DECLARE @SuperMenuActionTxnID INT=0
		IF (
				@MenuID>0 
				AND @MenuActionID >0
				AND @PermissionID > 0
				AND @CompanyID>0
				)
		BEGIN
			IF (NOT EXISTS ( SELECT 1 FROM SuperMenuActionTxn WITH (NOLOCK) WHERE MenuID = @MenuID AND MenuActionID=@MenuActionID ))
				BEGIN
					INSERT INTO SuperMenuActionTxn(MenuID,MenuActionID)
					VALUES(@MenuID,@MenuActionID)
					SET  @SuperMenuActionTxnID=IDENT_CURRENT('SuperMenuActionTxn')
				END
			ELSE
				BEGIN
					SELECT @SuperMenuActionTxnID=SuperMenuActionTxnID FROM SuperMenuActionTxn WITH (NOLOCK) WHERE MenuID = @MenuID AND MenuActionID=@MenuActionID  
				END


			IF (@SuperMenuActionTxnID>0 AND  NOT EXISTS ( SELECT 1 FROM SuperMenuTxn WITH (NOLOCK) WHERE SuperMenuActionTxnID =@SuperMenuActionTxnID AND PermissionID=@PermissionID))
				BEGIN
					INSERT INTO [dbo].SuperMenuTxn (
						SuperMenuActionTxnID
						,PermissionID
						,CompanyID
						)
					VALUES (
						@SuperMenuActionTxnID
						,@PermissionID
						,@CompanyID 
						)

					SET @ID = IDENT_CURRENT('SuperMenuTxn')
			END			
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

