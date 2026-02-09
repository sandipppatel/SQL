
CREATE PROCEDURE[Usp_SC_GetAll_Source_JobCollection]   
-- =============================================  
-- Author:  Apeksha Patel  
-- Create date: 17th Jan 2020  
-- Description: Get All Source List from JobCollection   
-- Parameters: Exec Usp_GetAll_Source_JobCollection  
-- =============================================  
-- Add the parameters for the stored procedure here  
  
AS  
    BEGIN  
        -- SET NOCOUNT ON added to prevent extra result sets from  
        -- interfering with SELECT statements.  
        SET NOCOUNT ON;  
        BEGIN TRY  
            --SELECT DISTINCT (Source)       
            --FROM JobCollection_Backup WITH (NOLOCK) --Direct Employer Database, Worksense SourcePros,  
  DECLARE @Source VARCHAR(500) = 'Direct Employer,SourcePros,Other';   
      SELECT Data AS Source FROM dbo.Split(@Source, ',');  
        END TRY  
        BEGIN CATCH  
            IF @@TRANCOUNT > 0  
                ROLLBACK TRANSACTION;  
            EXEC uspErrorHandling;  
        END CATCH;  
    END;

GO

