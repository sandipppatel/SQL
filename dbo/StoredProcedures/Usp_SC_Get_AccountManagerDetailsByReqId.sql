




CREATE PROCEDURE [Usp_SC_Get_AccountManagerDetailsByReqId]
-- =============================================
-- Author:		Aravindhan
-- Create date:	16-Jun-2022
-- Description:	Account Manager detail by its id
-- Parameters:		Exec Usp_SC_Get_AccountManagerDetailsByReqId  @RequirementId=3666

-- Revised By:		Aravindhan
-- Revised date:	16-Jun-2022
-- Description: added phone number
-- Parameters:		Exec Usp_SC_Get_AccountManagerDetailsByReqId  @RequirementId=3666
-- =============================================
-- Add the parameters for the stored procedure here
@RequirementId INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 SELECT 
					UM.UserId AS UserID,
					UM.DisplayUserName,
					Um.UserEmail,
					UM.WorkPhone As PhoneNumber		
			FROM Usermaster UM  WITH (NOLOCK)
		    INNER JOIN RequirementUserTxn RUT ON RUT.AccountManager = UM.UserID
			WHERE RUT.RequirementID = @RequirementId                             
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

