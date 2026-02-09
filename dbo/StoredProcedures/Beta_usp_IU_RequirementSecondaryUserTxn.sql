


CREATE PROCEDURE [Beta_usp_IU_RequirementSecondaryUserTxn]
-- =============================================
-- Author :Shailesh Desai
-- Create date	: 25/SEPT/2019
-- Description	: Insert/update RequirementSecondaryUserTxn
-- Parameters	: Exec [Beta_usp_IU_RequirementSecondaryUserTxn]
-- =============================================

@CreatedOrModifiedBy INT = 0
,@CompanyID TINYINT = NULL
,@RequirementSecondaryUserTxnType Beta_RequirementSecondaryUserTxn READONLY

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		IF ((SELECT Count(1) FROM @RequirementSecondaryUserTxnType) > 0)
					BEGIN
						
						INSERT INTO [dbo].[RequirementSecondaryUserTxn]
						(RequirementID
							,TeamLeadID
							,AccountManagerID
							,SDMID
							,CompanyID
							,CreatedBy
							,CreatedDate
						)
						SELECT a.RequirementID
								,a.TeamLeadID
								,a.AccountManagerID
								,a.SDMID
								,@CompanyID
								,@CreatedOrModifiedBy
								,GETDATE()								
						FROM @RequirementSecondaryUserTxnType a
							WHERE a.ReqSecondaryUserTxnID = 0
						
					END
	END TRY
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

