

  
CREATE PROCEDURE [Usp_SC_AutoComplete_SkillMaster]   
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 06-10-2022  
-- Description: Get all skill master  
-- EXEC Usp_SC_AutoComplete_SkillMaster 'dev'  
-- Update:  Restricted to display top 7 skills   
--   By Aravindhan on 27-Dec-2023  
-- =============================================  
 @SearchTerms varchar(500)=NULL  
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY  
   SELECT Top 7 CAST(SkillID AS nvarchar(20)) AS value,  
   SkillName AS text  
   FROM SkillMaster WITH(NOLOCK)  
   WHERE SkillName like @SearchTerms+'%'  
   ORDER BY SkillName  
   OPTION (RECOMPILE);  
 END TRY  
 BEGIN CATCH   
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO

