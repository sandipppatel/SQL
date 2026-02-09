CREATE PROCEDURE [Beta_usp_ClientMarkup_AlreadyExists] 
/*--------------------------------------------------------------------------------------------
Author		:	SWETA RANA
Created ON.	:	10/10/2016
Description    :	check whether markup exist 
Parameter	     :	EXEC [dbo].[Beta_usp_ClientMarkup_AlreadyExists] 
----------------------------------------------------------------------------------------------------*/
	@ClientID INT=0,
	@MarkupTypeID INT=0,
	@ConditionID INT =0,
	@BillRateMin DECIMAL(18,2) = 0.00,
	@BillRateMax DECIMAL(18,2) = 0.00,
	@MarkupAppliedOnID INT = 0,
	@MarkupAmount DECIMAL (18,2) = NULL,
	@CompanyID TINYINT = 1
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
		BEGIN
			SELECT CMM.MarkupID
			FROM ClientMarkupMaster CMM WITH(NOLOCK)
			WHERE CMM.ClientID = @ClientID 
			AND CMM.MarkupTypeID=@MarkupTypeID
			AND CMM.ConditionID=@ConditionID
			AND ISNULL(CMM.BillRateMin,0.00) = ISNULL(@BillRateMin,0.00)
			AND ISNULL(CMM.BillRateMax,0.00) = ISNULL(@BillRateMax,0.00)
			AND CMM.MarkupAppliedOnID=@MarkupAppliedOnID
			AND CMM.MarkupAmount=@MarkupAmount
			AND CMM.CompanyID=@CompanyID
			AND IsActive=1
		END

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

