CREATE PROCEDURE [dbo].[Usp_AI_U_JobCollection_JobCloseDate]         
-- =============================================         
-- Author      : Sunil Jadhav         
-- Create date : 16-09-2025         
-- Description : Update Job Status as Close         
-- =============================================    
/*    
Change History    
Srno   Updated date     User            DESC    
1      09-Oct-2025      Sandip Patel    Add Logic for updaeting Status. 
1      27-Nov-2025      Haresh Kyada	updaeting Status in rangamworks database update linked server ip based on envirements. 
*/    
AS         
BEGIN            
    BEGIN TRY         
        SET NOCOUNT ON;     
    
      SELECT JC.JobCollectionID
		INTO #AA
		FROM JobCollection JC WITH (NOLOCK)
		LEFT JOIN DEJobScrapedCollection DE WITH (NOLOCK) 
			ON DE.DEUniqueID = JC.DEUniqueID
		WHERE JC.JobStatus = 1 
		  AND DE.DEUniqueID IS NULL;


		-- 2️⃣ Update local table
		UPDATE JC
		SET JC.JobStatus = 0,
			JC.JobCloseDate = GETDATE()
		FROM JobCollection JC
		WHERE EXISTS (
			SELECT 1 FROM #AA aa WHERE aa.JobCollectionID = JC.JobCollectionID
		);


		-- 3️⃣ Update linked-server table
		UPDATE LS
		SET LS.IsExpired = 1,IsActive=0,
			LS.ModifiedDate = GETDATE()
		FROM [3.85.182.226].[healthworksstag].[dbo].candidatejobcollectiontxn LS
		INNER JOIN #AA aa ON aa.JobCollectionID = LS.JobCollectionID;
       
            
        ;With aa as (
        Select JC.JobCollectionID from JobCollection JC  WITH(NOLOCK) 
        INNER JOIN DEJobScrapedCollection DE WITH(NOLOCK) ON DE.DEUniqueID = JC.DEUniqueID 
         )
         Update JobCollection SET JobStatus = 1, ExpirationDate = dateadd(dd,1,getdate())
        where EXISTS(Select 1 from aa where aa.JobCollectionID = JobCollection.JobCollectionID)
 
             
  
        SET NOCOUNT OFF;        
    END TRY         
    BEGIN CATCH         
        EXEC dbo.Usperrorhandling;    
    END CATCH;         
END;

GO

