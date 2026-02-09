

CREATE PROCEDURE [Beta_usp_GetAll_Requirement_OtherLocation] 
/*
Author		:	Haresh Kyada
Created ON.	:	10/10/2017
Description :	Get Requirement Other Location Details
Parameter	:	exec [usp_GetAll_Requirement_OtherLocation]
				@RequirementID = 33549
				
*/
@CompanyID TINYINT=0
,@RequirementID INT = NULL

AS

BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		SELECT rol.RequirementOtherLocationID
			,rol.AddressID			
			,rol.ActualWorkOrderCode 
			,rol.OtherLocationComment
			,sm.StatusName
			,OtherAddress1=am.Address1
			,AM.ZIPCode
			,am.MainAddress
			,am.FullAddress
			,rol.RequirementID
			,OtherZIPCode=am.ZIPCode
			,OtherZIPCodeID=am.ZIPCodeID
			,OtherStatusID=rol.StatusID
		from RequirementOtherLocation rol WITH(NOLOCK)
		LEFT JOIN Beta_vw_AddressDetail AM  WITH(NOLOCK)
			ON am.AddressID=rol.AddressID		
		LEFT JOIN StatusMaster sm WITH(NOLOCK)
			on sm.StatusID=rol.StatusID
		WHERE RequirementID=@RequirementID AND rol.CompanyID=@CompanyID
	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

