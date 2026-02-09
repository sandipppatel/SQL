CREATE PROCEDURE [Usp_PiplineRequirement_ByClient]
	/*
Author		: Haresh
Created On	: 25/11/2015
Description	: Get All pipeline Requirement by Client 
Parameters	:
			EXEC  [dbo].[Usp_PiplineRequirement_ByClient] 39
			
*/
--Declare	
@ClientID int =NULL
	
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
			select rm.RequirementID,RequirementCode=rm.RequirementCode +' / ' + JTM.JobTitleText +' / '+ CM.CityName+','+SM.StateShortName
			+','+ZM.ZIPCode
			 from RequirementPipelineTxn rt with(nolock)
				inner join RequirementMaster RM with(nolock) 
					on rm.RequirementID=rt.PipeLinedRequirementID
				inner join JobTitleMaster jtm with(nolock)
					on jtm.JobTitleID=rm.JobTitleID
				inner join RequirementLocation RL  with(nolock)
					on rl.RequirementID=rm.RequirementID
				inner join AddressMaster AM  with(nolock)
					on am.AddressID=rl.AddressID
				inner join ZIPCodeMaster ZM   with(nolock)
					on zm.ZIPCodeID=am.ZIPCodeID
				inner join CityMaster CM   with(nolock)
					on zm.CityID=CM.CityID
				inner join StateMaster SM    with(nolock)
					on SM.StateID=CM.StateID
				where ClientID=@ClientID and rt.IsActive=1
						
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

