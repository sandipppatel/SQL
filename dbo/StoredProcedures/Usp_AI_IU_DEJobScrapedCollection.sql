
CREATE PROCEDURE [dbo].[Usp_AI_IU_DEJobScrapedCollection]     
-- =============================================     
-- Author      : Sunil Jadhav     
-- Create date : 15-09-2025     
-- Description : Insert DEJobScrapedCollection     
-- =============================================     
/*
Change History
Srno           Updated date             User                    DESC
1           30 Sept 2025           Sunil Jadhav            Added City ,State,Country in the table 
2           27 Oct 2025            Sunil Jadhav            Added [StateShortName]
*/
--DECLARE   
@DEJobs DEJobCollection READONLY   
AS     
 BEGIN        
         BEGIN TRY     
            SET NOCOUNT ON;  
	
INSERT INTO DEJobScrapedCollection(   
              [Client] ,
	          [JobTitle] ,
	          [Location] ,
	          [ZipCode] ,
	          [JobDescription] ,
	          [JVID] ,
	          [DEUniqueID] ,
	          [JobScrapedDate] ,
	          [OnetSOCCodeMasterId],
	          CreateDate,
			  [City],
		      [State],
		      [Country],
			  [StateShortName]
			  )   
             SELECT    
                  RTrim (LTRIM([Client]))AS Client ,
	              [JobTitle] ,
	              [Location] ,
	              [ZipCode] ,
	              [JobDescription] ,
	              [JVID] ,
	              [DEUniqueID] ,
	              [JobScrapedDate] ,
	              [OnetSOCCodeMasterId],
	              Getdate(),
				  [City],
				  [State],
				  [Country],
				  [StateShortName]
            FROM @DEJobs DE   


 SET NOCOUNT OFF;    
     
   END TRY     
         BEGIN CATCH     
             EXEC dbo.Usperrorhandling;     
         END CATCH;     
     END;

GO

