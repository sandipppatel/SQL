 CREATE PROCEDURE [dbo].[Usp_AI_Truncate_DEJobScrapedCollection]       
-- =============================================       
-- Author      : Sunil Jadhav       
-- Create date : 15-09-2025       
-- Description : Truncate DEJobScrapedCollection      
-- =============================================       
/*  
Change History  
Srno   Updated date   User            DESC  
*/  
AS       
BEGIN          
    BEGIN TRY       
        SET NOCOUNT ON;     

     Truncate Table DEJobScrapedCollection

        SET NOCOUNT OFF;      
    END TRY       
    BEGIN CATCH       
        EXEC dbo.Usperrorhandling;  
    END CATCH;       
END;

GO

