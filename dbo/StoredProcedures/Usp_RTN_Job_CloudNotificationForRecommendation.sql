
CREATE PROCEDURE [Usp_RTN_Job_CloudNotificationForRecommendation]
--=============================================
--	Author		: Sandip Patel
--	Created On	: 03/April/2018
--	Description	: This is a job schedule for Job Recommendation Push Notification. It gets last created requirement in SP and call to notification Stored proc for saving a records.
--=============================================
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;


             IF OBJECT_ID('tempdb.dbo.#LastCreatedRequirements') IS NOT NULL
                 BEGIN
                     DROP TABLE dbo.#LastCreatedRequirements;
                 END;
             
		   CREATE TABLE #LastCreatedRequirements
             (RN            INT NOT NULL IDENTITY(1, 1),
              RequirementID INT
             );
            
		   INSERT INTO #LastCreatedRequirements(RequirementID)
                    SELECT RM.RequirementID
                    FROM RequirementMaster RM WITH (NOLOCK)
                         INNER JOIN RequirementStatusTxn RS WITH (NOLOCK) ON RM.RequirementID = RS.RequirementID
                    WHERE CAST(CreatedDate AS DATETIME) BETWEEN CAST(DATEADD(HH, -6, GETDATE()) AS DATETIME) AND CAST(GETDATE() AS DATETIME)
                          AND RS.StatusID IN(1, 6);
             
		   
		   DECLARE @Min INT= 1, @Max INT=
             (
                 SELECT COUNT(1)
                 FROM #LastCreatedRequirements
             ), @TempRequirementID INT= 0;
             WHILE @Min <= @Max
                 BEGIN
                     SELECT @TempRequirementID = RequirementID
                     FROM #LastCreatedRequirements
                     WHERE RN = @Min;
		  
                     EXEC [dbo].[Usp_RTN_IU_CloudNotificationForRecommendation] @RequirementID = @TempRequirementID
                     --SELECT @TempRequirementID;
                     IF @Min < @Max
                         BEGIN
                             WAITFOR DELAY '00:01:00';
                         END;
                     SET @Min = @Min + 1;
                 END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

