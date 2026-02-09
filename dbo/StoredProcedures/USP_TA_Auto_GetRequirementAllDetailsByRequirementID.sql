


CREATE PROCEDURE [USP_TA_Auto_GetRequirementAllDetailsByRequirementID]
--===========================================================    
--Author  : Abhishek Dhoriya    
--Updated On : 01/01/2025   
--Description : Get Requirement All Details From RequirementMaster Table by passing RequirementID    
--Parameters : Exec [USP_TA_Auto_GetRequirementAllDetailsByRequirementID] '52382'    
--===========================================================    
/*----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.      UpdatedDate              UpdatedBy                   Description  
1.         01-01-2025               Abhishek                    Created the Procedure For automation requriment  
----------------------------------------------------------------------------------------------------  
*/ 
@RequirementID NVARCHAR(MAX) = ''
AS
 BEGIN
	SELECT RM.RequirementID,
		ISNULL(RequirementCode,'')AS RequirementCode,
		ISNULL(RM.JobTitleID,'')AS JobTitleID,
		ISNULL(RM.JobTypeID,'') AS JobTypeID,
		ISNULL(RM.ClientID,'') AS ClientID,
		ISNULL(RM.CategoryID,'') AS CategoryID,
		ISNULL(RM.PositionsOpened,'') AS PositionsOpened,
		ISNULL(RM.Slots,'') AS Slots,
		ISNULL(RM.RequirementOpenDate,'') AS RequirementOpenDate,
		ISNULL(RM.SubjectLine,'') AS SubjectLine,
		ISNULL(JTM.JobtitleText,'')  As RequirmentJobTitle,
		ISNULL(Concat (CTM.CityName,',', STM.StateShortName, ' ', ZCM.ZipCode),'') AS JobLocation,
		ISNULL(SM.StatusID,'') AS RequirementStatusID, 
		ISNULL(SM.StatusName,'') AS RequirementStatusName, 
		ISNULL(SM.StatusDescription,'') AS RequirementStatusDesc
	FROM RequirementMaster RM
	     LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON RM.JobTitleID = JTM.JobTitleID
				LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
				LEFT JOIN AddressMaster AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
				LEFT JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON AM.ZipcodeID = ZCM.ZipcodeID
				LEFT JOIN CityMaster CTM WITH (NOLOCK) ON ZCM.CityID = CTM.CityID
				LEFT JOIN StateMaster STM WITH (NOLOCK) ON CTM.StateID = STM.StateID
				LEFT JOIN RequirementStatusTxn RSTXN WITH (NOLOCK) on RM.RequirementID = RSTXN.RequirementID  
				LEFT JOIN StatusMaster SM WITH (NOLOCK) ON RSTXN.StatusID = SM.StatusID
		WHERE RM.RequirementID = @RequirementID
	 END

GO

