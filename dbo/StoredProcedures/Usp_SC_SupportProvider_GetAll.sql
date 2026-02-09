
CREATE PROCEDURE[Usp_SC_SupportProvider_GetAll]  
-- =============================================  
-- Author  : Shilpa Kulkarni 
-- Create date : 26-06-2024  
-- Description : Get All Record of Support Provider  
-- Parameters : Exec [Usp_SC_SupportProvider_GetAll] 1,20,'ad','companyID',1,0,0,0,1  
-- =============================================  
@SearchString      VARCHAR(100) = NULL,  
@Flag              INT          = 0,  
@IncludeActiveOnly BIT          = 0  
AS  
     BEGIN  
         BEGIN TRY  
            SET NOCOUNT ON;               
			SELECT spm.SupportProviderID,  
			spm.SupportProviderCode,  
			spm.SupportProviderName,  
			spm.IsActive      
			FROM SupportProviderMaster spm WITH (NOLOCK)  
			WHERE(((@SearchString <> ''  
					AND @SearchString IS NOT NULL)  
					AND spm.SupportProviderName LIKE '%'+@SearchString+'%')  
				OR ((@SearchString IS NULL  
		OR @SearchString = '')  
					AND (1 = 1)))  
					AND ((@IncludeActiveOnly = 1  
					AND spm.IsActive = 1)  
		OR (@IncludeActiveOnly = 0  
					AND 1 = 1))   
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

