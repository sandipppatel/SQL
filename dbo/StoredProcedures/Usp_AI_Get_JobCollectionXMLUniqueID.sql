 CREATE PROCEDURE [dbo].[Usp_AI_Get_JobCollectionXMLUniqueID]  
-- =============================================  
-- Author      : Sunil Jadhav  
-- Create date : 11-09-2025  
-- Description : Get JobCollection XMLUniqueID In returen after verifying the if it exists in JobCollection 
-- Parameters  : Exec [Usp_AI_Get_JobCollectionXMLUniqueID]@XMLUniqueID
-- =============================================  
--DECLARE
@DEUniqueID JobCollectionXMLUniqueID READONLY
AS  
 BEGIN     
         BEGIN TRY  
            SET NOCOUNT ON;

           UPDATE J
           SET J.ExpirationDate = DATEADD(DAY, 1, CAST(GETDATE() AS DATETIME))
           FROM JobCollection J
           INNER JOIN @DEUniqueID X ON J.DEUniqueID = X.XMLUniqueID;
        
		SELECT X.XMLUniqueID
		 FROM  @DEUniqueID X
		 WHERE NOT EXISTS  (Select 1 FROM JobCollection WITH (NOLOCK)WHERE JobCollection.DEUniqueID=x.XMLUniqueID)

			SET NOCOUNT OFF; 
  
   END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

