
CREATE PROCEDURE [Usp_SC_Get_AccountManagerDetailsByClientId]
-- =============================================
-- Author:		vishakha thorave
-- Create date:	26-02-2024
-- Description:	Account Manager detail by its id
-- Parameters:	Exec Usp_SC_Get_AccountManagerDetailsByClientId 9042
-- =============================================
-- Add the parameters for the stored procedure here
@requirementId INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 IF Exists(SELECT UM.UserId	
						FROM Usermaster UM  WITH (NOLOCK)
						INNER JOIN ClientHolding  CH ON CH.AccountManagerID = UM.UserID
						INNER JOIN RequirementMaster RM ON CH.ClientID = RM.ClientID
						WHERE RM.RequirementID = @RequirementId)
				BEGIN
					SELECT 
						UM.UserId AS UserID,
						UM.DisplayUserName,
						Um.UserEmail,
						UM.WorkPhone As PhoneNumber		
					FROM Usermaster UM  WITH (NOLOCK)
					INNER JOIN ClientHolding  CH ON CH.AccountManagerID = UM.UserID
					INNER JOIN RequirementMaster RM ON CH.ClientID = RM.ClientID
					WHERE RM.RequirementID = @RequirementId 
				END
			ELSE 
				BEGIN
					 SELECT 
						UM.UserId AS UserID,
						UM.DisplayUserName,
						Um.UserEmail,
						UM.WorkPhone As PhoneNumber		
					FROM Usermaster UM  WITH (NOLOCK)
					INNER JOIN RequirementUserTxn RUT ON RUT.AccountManager = UM.UserID
					WHERE RUT.RequirementID = @RequirementId    
				END		                           
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

