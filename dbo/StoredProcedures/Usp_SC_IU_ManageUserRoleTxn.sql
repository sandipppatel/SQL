
CREATE PROCEDURE[Usp_SC_IU_ManageUserRoleTxn]
--================================================
--	Author		: Haresh Kyada
--	Created On	: 07 OCT 2022
--================================================
@UserID INT=0
,@RoleID INT=0
,@ClientID INT=0
,@CompanyID INT=1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

			 IF(@ClientID=0)
				BEGIN
					SET @ClientID=NULL
				END
			 IF(@UserID>0 AND @RoleID>0)
				BEGIN
					IF NOT EXISTS(SELECT 1 FROM ManageUserRoleTxn WITH(NOLOCK) WHERE UserID=@UserID AND RoleID=@RoleID)
						BEGIN
							INSERT INTO ManageUserRoleTxn(UserID,RoleID,ClientID,CompanyID)
							VALUES(@userID,@RoleID,@ClientID,@CompanyID)
						END 
				END            
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;             
         END CATCH;
     END;

GO

