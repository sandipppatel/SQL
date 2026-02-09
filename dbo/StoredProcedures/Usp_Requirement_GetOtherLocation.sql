
CREATE PROCEDURE [Usp_Requirement_GetOtherLocation] 
/*
Author		:	Haresh
Created ON.	:	10-Dec-2015
Description :	Get Requirement Other Location Details
Parameter	:	exec [Usp_Requirement_GetOtherLocation]
				@RequirementID = 33549
				
*/
@RequirementID int = NULL

AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		select rol.RequirementOtherLocationID
		,rol.AddressID
		,rol.StatusID
		,rol.ActualWorkOrderCode 
		,rol.OtherLocationComment
		,sm.StatusName
		,coalesce(am.Address1,',') + ','+ zm.ZIPCode as OtherAddress
		,ctm.CityName+','+stm.StateShortName+','+zm.ZIPCode as MarketingAddress
	from RequirementOtherLocation rol with(nolock)
	left join AddressMaster am with(nolock)
		on am.AddressID=rol.AddressID
	left join ZIPCodeMaster zm with(nolock)
		on zm.ZIPCodeID=am.ZIPCodeID
	left join CityMaster ctm with(nolock)	
		on ctm.CityID=zm.CityID
	left join StateMaster stm with(nolock)	
		on stm.StateID=ctm.StateID
	left join CountryMaster cttm with(nolock)
		on stm.CountryID=cttm.CountryID 
	left join StatusMaster sm with(nolock)
		on sm.StatusID=rol.StatusID
where RequirementID=@RequirementID
	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

