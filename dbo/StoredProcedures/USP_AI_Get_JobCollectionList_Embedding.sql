CREATE PROCEDURE [dbo].[USP_AI_Get_JobCollectionList_Embedding]  
-- =============================================  
-- Author        : Kushal K P  
-- Create Date   : 18-11-2025  
-- Description   : Returns the top N job records from JobCollection  
--                 where DEUniqueID is NOT NULL and JobStatus = 1,  
--                 ordered by jobcollectionID DESC, and NOT previously processed (i.e., not in JobCollectionListTxn).  
-- Usage         : EXEC [dbo].[USP_AI_Get_JobCollectionList_Embedding] @Top = 1000  
-- =============================================  
-- Change History  
-- Sr,No  Name             Date         CAB ID/Reason         Changes  
-- 1      Kushal K P      18/11/2025    Initial               Initial creation  
-- 2      Kushal K P      18/11/2025    Added txn logic       Added logic to avoid recurring JobCollectionIDs using JobCollectionListTxn.  
-- =============================================  
    @Top INT = 1000  
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  
  
        -- 1. Declare a temporary table to hold the selected JobCollectionIDs  
        CREATE TABLE #TempJobCollections  
        (  
            JobCollectionID INT
        );  
  
        -- 2. Select the Top N unprocessed jobs and insert them into the temp table  
        INSERT INTO #TempJobCollections (JobCollectionID)
        SELECT TOP (@Top)
            jc.JobCollectionID
        FROM TalentArbor.dbo.JobCollection jc WITH (NOLOCK)
        INNER JOIN aidatalake.dbo.RequirementSMetaData rsm WITH (NOLOCK)
            ON rsm.RequirementID = jc.JobCollectionID
            AND rsm.SourceID = 3
        LEFT JOIN dbo.JobCollectionListTxn jct WITH (NOLOCK)
            ON jc.JobCollectionID = jct.JobCollectionID
        WHERE
            jc.DEUniqueID IS NOT NULL
            AND jc.JobStatus = 1
            AND jct.JobCollectionID IS NULL
        ORDER BY
            jc.JobCollectionID DESC;
 
  
        -- 3. Insert the JobCollectionIDs from the temp table into the transaction table to mark them as processed  
        INSERT INTO [dbo].[JobCollectionListTxn] (JobCollectionID, CreatedDate)  
        SELECT JobCollectionID, GETDATE()  
        FROM #TempJobCollections;  
  
        -- 4. Return the selected job records  
        SELECT  
            JobCollectionID  
            -- JobDescription  
        FROM  
            #TempJobCollections;  
  
        SET NOCOUNT OFF;  
    END TRY  
    BEGIN CATCH  
        EXEC dbo.uspErrorHandling;  
    END CATCH;  
END

GO

