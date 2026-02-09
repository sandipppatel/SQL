CREATE PROCEDURE[Usp_SC_IU_ClientUserTxn]  
-- =============================================  
-- Author  : Suchit Khunt  
-- Create date : 06-02-2022  
-- Description : Insert ClientUserTxn for Mapping User with to client. Client has mapped to multiple users.  
  
/*  
 Parameters : Exec [Usp_SC_IU_ClientUserTxn]    
*/  
  
-- =============================================  
@RoleID   INT = 0,  
@ClientID INT = 0,  
@UserID   INT = 0  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
             DECLARE @ID INT, @CompanyUserTypeID INT = 0;   
    SELECT @CompanyUserTypeID = CompanyUserTypeID  --Changed by Nevish for Role based access  
    FROM RoleMaster WITH (NOLOCK)  
    WHERE RoleID = @RoleID;  
             --IF(@RoleID = 7)   --Changed by Nevish for Role based access  
             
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
                          
     
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

