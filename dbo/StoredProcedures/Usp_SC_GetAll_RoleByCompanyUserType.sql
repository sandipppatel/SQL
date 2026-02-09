
CREATE PROCEDURE[Usp_SC_GetAll_RoleByCompanyUserType]  
-- =============================================  
-- Author  : Vishakha Thorave  
-- Create date : 05-04-2024  
-- Description : Get All Record for Support Provider  
--Parameters : Exec [Usp_SC_GetAll_RoleByCompanyUserType]  
-- =============================================  
@CompanyUserTypeID int = 0  
AS  
BEGIN  
		BEGIN TRY  
		SET NOCOUNT ON;  
			SELECT   
				RoleID,  
				RoleName AS RoleText  
			FROM RoleMaster WITH(NOLOCK)
			WHERE CompanyUserTypeID = @CompanyUserTypeID
		END TRY  
		BEGIN CATCH  
			EXEC dbo.Usperrorhandling;          
		END CATCH;  
END;

GO

