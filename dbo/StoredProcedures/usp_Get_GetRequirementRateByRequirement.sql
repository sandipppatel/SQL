CREATE PROCEDURE [usp_Get_GetRequirementRateByRequirement] 
/*
Author		:	Nehal
Created ON.	:	01/11/2015
Description :	Get usp_Get_GetRequirementRateByRequirement
Parameter	:	exec [usp_Get_GetRequirementRateByRequirement] 
					--Will provide you param soon   
*/
 @RequirementID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		SELECT RR.RequirementRateID,
			RR.BillRateFromClient,
			RR.PayRateToCandidate,
			RR.PayRateTypeID,
			RR.RequirementID
		FROM [dbo].RequirementRate RR WITH (NOLOCK)
			LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = RR.RequirementID
			LEFT OUTER JOIN PayRateTypeMaster PRTM WITH (NOLOCK) ON PRTM.PayRateTypeID = RR.PayRateTypeID
		WHERE RR.RequirementID = @RequirementID
	SET NOCOUNT OFF	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

