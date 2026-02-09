
CREATE PROCEDURE[Usp_SC_I_ScannedViewJob]
-- =============================================
-- Author:		Sunil Patel
-- Create date:	18th Feb 2022
-- Description:	To insert job view by user in scanned job listing.
-- EXEC Usp_SC_I_ScannedViewJob 1,2
-- =============================================
-- Add the parameters for the stored procedure here
@JobCollectionId  int,
@CreatedBy int,
@ClientID INT,
@ModifyClick int
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from    
    SET NOCOUNT ON;
    -- Insert statements for procedure here
    BEGIN TRY
		DECLARE @return_value AS INT=0

		SET @return_value = (SELECT isnull(sum(SPT.MaxUniqueJob + SEH.CarryForwardUniqueJob - SEH.UsedUniquejob),0)			
					FROM SubscriptionPlanTxn SPT WITH(NOLOCK)
					LEFT JOIN SubscriptionEmployerTxn SETxn WITH(NOLOCK)
						ON SPT.SubscriptionPlanID=SETxn.SubscriptionPlanID		
					LEFT JOIN SubscriptionEmployerTxnHistory SEH WITH(NOLOCK)                                      
						ON SEH.SubscriptionEmployerTxnID=SETxn.SubscriptionEmployerTxnID
					WHERE 
						SETxn.EmployerID = @ClientID
						AND CAST(GETUTCDATE() as date) BETWEEN CAST(SEH.StartDate as date) AND CAST(SEH.EndDate as date)
						AND SEH.SubscriptionStatusID IN (1,3))

		IF @return_value <> 0
		BEGIN

			BEGIN TRANSACTION;

			IF @ModifyClick <> 0 
			--BEGIN			
			--	--EXEC @return_value = USP_SC_U_EmployerJobScanTxn @ClientID
			--	EXEC USP_SC_Get_EmployerJobScanCount @ClientID
			--END
			--ELSE
			BEGIN
					--UPDATE JOB SCAN COUNT
					DECLARE @ModifyCount AS INT = 0

					--NOT EXIST
					SELECT @ModifyCount = (SELECT COUNT(*) FROM ScannedViewJob WHERE JobCollectionID = @JobCollectionID) 
					IF  @ModifyCount = 0
					BEGIN
						SET @ModifyClick = 0
						--EXEC @return_value = USP_SC_U_EmployerJobScanTxn @ClientID
						--EXEC USP_SC_Get_EmployerJobScanCount @ClientID
					END
					ELSE
					BEGIN
						SELECT @ModifyCount = (SELECT COUNT(*)+1 FROM ScannedViewJob WHERE JobCollectionID = @JobCollectionID AND ModifyClick = 1)

						--IF @ModifyCount%10 = 0
						--	--EXEC @return_value = USP_SC_U_EmployerJobScanTxn @ClientID
							
					END				
			END

			INSERT INTO ScannedViewJob(JobCollectionId,CreatedBy,ModifyClick)       
					VALUES(@JobCollectionId,@CreatedBy,@ModifyClick)				
		   
			

			--select @return_value
			COMMIT TRANSACTION;

			IF @ModifyClick = 0 OR @ModifyCount%10 = 0
					EXEC USP_SC_U_EmployerJobScanTxn @ClientID
			ELSE
				EXEC USP_SC_Get_EmployerJobScanCount @ClientID

		END
		ELSE
			--select 999999 -- Error Code for No Credit found
			EXEC USP_SC_Get_EmployerJobScanCount @ClientID

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

