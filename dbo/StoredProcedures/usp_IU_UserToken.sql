
CREATE PROCEDURE [usp_IU_UserToken] 

/*
Author		: Shailesh Desai
Updated On	: 11/07/2017
Description	: Insert or update for user token setting for notification
Parameters	: Exec [usp_IU_UserToken] 'duv_f7YOpMI:APA91bHt90T_GMTJkXI_JFOno_o6MsxMLVaKq43j555KfYz_r4yJyp5ik93EKOnVQUzwHwEgl8M5S6Em9SWrhusbAfuuIujcdBeLddoTmOTS6YPXDjiVIWAYe_LJgoV1npHn8YU7fM2c',1341
*/

(@TokenID   NVARCHAR(500) = NULL,
 @UserEmail VARCHAR(255)  = NULL)

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @UserID INT= 0, @ID INT= 0;
             SET @UserID =
             (
                 SELECT UserID
                 FROM UserMaster
                 WHERE UserEmail = @UserEmail AND IsActive = 1
             );
             IF(@UserID <> 0)
                 BEGIN
                     IF @TokenID IS NOT NULL
                        AND @TokenID <> ''
                         BEGIN
					   IF EXISTS
						  (
							 SELECT UserID from UserMaster where RoleID in (2,5,6,9) AND  USERID = @UserID
							 AND NOT EXISTS (SELECT 1 FROM UserTokenTxn UTT where UTT.TokenID = @TokenID AND UTT.USERID = @UserID)
						  )
                                 BEGIN
                                     INSERT INTO UserTokenTxn
                                     (UserID,
                                      TokenID,
                                      IsActive,
                                      CreatedDate
                                     )
                                     VALUES
                                     (@UserID,
                                      @TokenID,
                                      1,
                                      GETDATE()
                                     );
                                     SET @ID = IDENT_CURRENT('UserTokenTxn');
                                 END;
					    ELSE IF NOT EXISTS
                             (
                                 SELECT 1
                                 FROM UserTokenTxn
                                 WHERE USERID = @UserID AND TokenID = @TokenID
                             )
                                 BEGIN
                                     INSERT INTO UserTokenTxn
                                     (UserID,
                                      TokenID,
                                      IsActive,
                                      CreatedDate
                                     )
                                     VALUES
                                     (@UserID,
                                      @TokenID,
                                      1,
                                      GETDATE()
                                     );
                                     SET @ID = IDENT_CURRENT('UserTokenTxn');
                                 END;
                             ELSE
                                 BEGIN
                                     UPDATE UserTokenTxn
                                       SET
                                           TokenID = @TokenID
                                     WHERE UserId = @UserID;
                                     SET @ID =
                                     (
                                         SELECT UserTokenID
                                         FROM UserTokenTxn
                                         WHERE UserId = @UserID
                                     );
                                 END;
                         END;
                 END;
             ELSE
                 BEGIN
                     SET @ID = -1;
                 END; 	 	 
             --Select  IDENT_CURRENT('UserTokenTxn')

             SET NOCOUNT OFF;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

