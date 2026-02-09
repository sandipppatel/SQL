
CREATE PROCEDURE [dbo].[Usp_ML_Get_LatestRequirementIndicator]
-- =============================================
-- Author: Sandip Patel
-- Create date: 09/21/2020
-- Description: Get latest Requirement, that is used for calculating the requirement indicator score.
-- EXEC [Usp_ML_Get_LatestRequirementIndicator] 
-- =============================================
/*
-- =============================================
-- Change History
-- =============================================
Sr		Date		UpdatedBy			Desc
1		26/Mar/2021	Sandip patel		Change Where Condition - Set Once Month and get only Open Job and Ignore RIndicator Record exists.
*/
@dt DATETIME = null
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             --DECLARE @dt DATETIME =
             --(
             --    SELECT Dtime
             --    FROM GetLatestRequirementAtDatetime WITH (NOLOCK) WHERE ID = 2
             --);
	   		  
	   SET @dt = DATEADD(month,-1, GETDATE());

	   Select RequirementID, CreatedDate INTO #Tmp from (
                     SELECT RequirementID , RM.CreatedDate
                     FROM RequirementMaster RM WITH (NOLOCK)
                     WHERE CAST(RM.CreatedDate as DATE) >  CAST(@dt AS DATE)
				 --and NOT EXISTS (Select 1 from RequirementIndicator R WITH(NOLOCK) WHERE RM.RequirementID = R.RequirementID )
				 AND EXISTS(SElect 1 from RequirementStatusTxn RST WITH(NOLOCK) WHERE RST.RequirementID  = RM.RequirementID and RST.StatusID =1)
				)X

		  IF EXISTS
             (
                 SELECT 1
                 FROM #Tmp
             )
                 BEGIN
				Select  RequirementID from #Tmp

			 -- BEGIN TRY
				--BEGIN TRANSACTION
					  -- UPDATE [dbo].[GetLatestRequirementAtDatetime]
						 --SET
							--Dtime = Getdate()
					  --  where ID = 2;
				--COMMIT TRANSACTION
			 -- END TRY
			 -- BEGIN CATCH
				--if @@TRANCOUNT >=1
				--    BEGIN
				--	   ROLLBACK TRANSACTION
				--    END
			 -- END CATCH;


				  DROP TABLE #Tmp
                 END;
             ELSE
                 BEGIN
                     SELECT TOP 0 NULL AS RequirementID;
                     RETURN;
                 END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
             SELECT 0 AS RequirementID;
         END CATCH;
     END;

GO

