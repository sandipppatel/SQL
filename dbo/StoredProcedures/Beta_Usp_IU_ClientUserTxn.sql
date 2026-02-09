CREATE PROCEDURE [Beta_Usp_IU_ClientUserTxn]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 29-07-2020
-- Description	: Insert ClientUserTxn for Mapping User with to client. Client has mapped to multiple users.

/*
	Parameters	: Exec [Usp_IU_ClientUserTxn]  
*/

-- =============================================
@RoleID   INT = 0,
@ClientID INT = 0,
@UserID   INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT;
             IF(@RoleID = 40)
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM ClientUserTxn WITH (NOLOCK)
                           WHERE ClientID = @ClientID
                                 AND UserID = @UserID
                       ))
                         BEGIN
                             INSERT INTO [dbo].ClientUserTxn
                             (ClientID,
                              UserID
                             )
                             VALUES
                             (@ClientID,
                              @UserID
                             );
                             SET @ID = IDENT_CURRENT('ClientUserTxn');
                         END;
                 END;        
			ELSE
				BEGIN
					DELETE FROM ClientUserTxn 
                           WHERE ClientID = @ClientID
                                 AND UserID = @UserID
				END
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

