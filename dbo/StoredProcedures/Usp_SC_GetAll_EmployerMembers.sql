
CREATE PROCEDURE [Usp_SC_GetAll_EmployerMembers]  
-- ==========================================================================  
-- Desc:      GetAll  community members  
-- Auth:      vishakha thorave  
-- Date:      17 may 2024 
-- EXEC       Usp_SC_GetAll_EmployerMembers   
-- ========================================================================== 
@ClientID INT = 0  
AS  
	BEGIN  
		SET NOCOUNT ON;  
			BEGIN TRY  
				BEGIN  
					
					BEGIN  
						Select 
							U.UserID, 
							U.UserEmail,
							U.DisplayUserName as UserName,
							C.ClientName 
						from UserMaster U WITH (NOLOCK)
						Inner join ClientUserTxn CUT WITH (NOLOCK) 
							ON CUT.UserID  = U.UserID
						Inner join ClientMaster C WITH (NOLOCK) 
							ON C.ClientID  = CUT.ClientID
						where CUT.ClientID =@ClientID
					END;      
				END;  
			END TRY  
			BEGIN CATCH  
				EXEC dbo.Usperrorhandling;  
			END CATCH;   
		SET NOCOUNT OFF;  
	END;

GO

