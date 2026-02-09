


CREATE PROCEDURE [Usp_SC_GetAll_OfferDecisionMaster]
-- =============================================
-- Author:		Aravindhan
-- Create date: 25-Aug-2022
-- Description: Get all offer decision master list
-- select * from OfferDecisionMaster

-- Revised History:
--  Name : Sunil Patel
--	Date : 7th Sept 2022
--	DESC : Removed Rollback TRAN 
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT 
		 OfferDecisionID,
		 OfferDecisionText,
		 CompanyID
  FROM [dbo].[OfferDecisionMaster] WITH(NOLOCK)
	END TRY
	BEGIN CATCH	   
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

