CREATE PROCEDURE [dbo].[USP_SC_JobSeeker_Get_JobAlertTAResult]     
-- -- =============================================       
-- /*       
--Author       : Sunil Jadhav     
--Created date :  23 Dec 2025       
-- Description  : JobAlert req from TA   
-- Parameter  : EXEC [USP_SC_JobSeeker_Get_JobAlertTAResult] @TARequirementIDS='1234,5678,125,456'      
-- -- ============================================= 
--DECLARE
@TARequirementIDS VARCHAR (MAX)=NULL
AS
BEGIN  
BEGIN TRY
    SET NOCOUNT ON;

	
IF @TARequirementIDS IS NOT NULL AND @TARequirementIDS <>''
BEGIN
	SELECT 
            JT.JobTitleText,
            JTM.JobTypeText,
            OTM.DisplayCaption AS RemoteOptionType,
            RM.RequirementDuration,
            RM.RequirementID,
            DM.DepartmentName,
            CM.ClientName,
            vw_Add.BaseAddress AS Location,
            RM.CreatedDate,
            CM.ClientID,           
            linked.TalentChannelID
        FROM [dbo].RequirementMaster RM WITH (NOLOCK)                      
        LEFT JOIN [dbo].JobTitleMaster JT WITH (NOLOCK) 
                ON JT.JobTitleID = RM.JobTitleID      
        LEFT JOIN [dbo].JobTypeMaster JTM WITH (NOLOCK) 
                ON JTM.JobTypeID = RM.JobTypeID      
        LEFT JOIN [dbo].RemoteOptionTypeMaster OTM WITH (NOLOCK) 
                ON OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID      
        LEFT JOIN [dbo].DepartmentMaster DM WITH (NOLOCK) 
                ON DM.DepartmentID = RM.DepartmentID      
        LEFT JOIN [dbo].ClientMaster CM WITH (NOLOCK) 
                ON CM.ClientID = RM.ClientID      
        LEFT JOIN [dbo].RequirementLocation RL WITH (NOLOCK) 
                ON RL.RequirementID = RM.RequirementID      
        LEFT JOIN [dbo].AddressMaster AM WITH (NOLOCK) 
                ON RL.AddressID = AM.AddressID      
        LEFT JOIN [dbo].vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
                ON vw_Add.AddressID = AM.AddressID 
        LEFT JOIN [dbo].LinkedServerMaster linked WITH (NOLOCK) 
                ON linked.CompanyID = RM.CompanyID
        WHERE RM.RequirementID IN (Select VALUE FROM STRING_SPLIT (@TARequirementIDS,','))
END
ELSE 
BEGIN 
  SELECT    NULL AS JobTitleText,
            NULL AS JobTypeText,
            NULL AS RemoteOptionType,
            NULL AS RequirementDuration,
            NULL AS RequirementID,
            NULL AS DepartmentName,
            NULL AS ClientName,
            NULL AS Location,
            NULL AS CreatedDate,
            NULL AS ClientID,           
            3 AS    TalentChannelID
END


END TRY                
 BEGIN CATCH                
  EXEC uspErrorHandling;                
 END CATCH;                
END;

GO

