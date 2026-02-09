
CREATE PROCEDURE [Usp_SC_GetAll_AccountManagerDetail]
-- =============================================
-- Author:		Aravindhan
-- Create date:	07-Jul-2022
-- Description:	Account Manager detail by its Client ID
-- Parameters:		Exec [Usp_SC_GetAll_AccountManagerDetail]  @ClientId=3462
-- =============================================
@ClientId INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 SELECT 
					UM.UserId AS UserID,
					UM.DisplayUserName,
					Um.UserEmail,
					CH.ClientId	
					FROM Usermaster UM  WITH (NOLOCK)
						INNER JOIN ClientHolding CH WITH (NOLOCK) 
							ON CH.AccountManagerID = UM.UserId			
						WHERE CH.ClientID = @ClientId			                            
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

