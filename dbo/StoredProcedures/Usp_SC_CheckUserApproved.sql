
CREATE PROCEDURE [Usp_SC_CheckUserApproved] 
-- =============================================
-- Author:		Aravindhan. R
-- Create date: 16-09-2021
-- Description:	Check user  approved
-- EXEC command : [Usp_SC_CheckUserApproved] 'aravindhn@rangam.com', 1
-- =============================================
-- Add the parameters for the stored procedure here
@Email VARCHAR(250) = NULL
AS
     BEGIN
       
         SET NOCOUNT ON;

             BEGIN
                 IF EXISTS
                 (
                     SELECT 1
                     FROM UserApprovalTxn UAT WITH (NOLOCK)
					 INNER JOIN Usermaster UM ON UM.UserID = UAT.UserID 
                     WHERE UM.UserEmail = @Email and UAT.StatusID = 2
                 )                   
                     BEGIN
                         SELECT 2;
                     END;
                 ELSE
                     BEGIN
                         SELECT 0;
                     END;
             END;         
            
     END;

GO

