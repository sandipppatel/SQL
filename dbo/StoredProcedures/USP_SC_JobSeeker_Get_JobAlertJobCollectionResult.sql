CREATE PROCEDURE [dbo].[USP_SC_JobSeeker_Get_JobAlertJobCollectionResult]     
-- -- =============================================       
-- /*       
--Author       : Sunil Jadhav     
--Created date :  23 Dec 2025       
-- Description  : JobAlert req from Job Collection    
-- Parameter  : EXEC [USP_SC_JobSeeker_Get_JobAlertJobCollectionResult] @JCRequirementIDS='1234,5678,125,456'      
-- -- ============================================= 
--DECLARE
@JCRequirementIDS VARCHAR (MAX)=NULL
AS
BEGIN  
BEGIN TRY
    SET NOCOUNT ON;

	
IF @JCRequirementIDS IS NOT NULL AND @JCRequirementIDS <>''
BEGIN
	SELECT top 5000
            JC_Zipcode.JobTitle AS JobTitleText,
            NULL AS JobTypeText,
            NULL AS RemoteOptionType,
            NULL AS RequirementDuration,
            JC.JobCollectionID AS RequirementID,
            NULL AS DepartmentName,
            JC.Client AS ClientName,
            JC.Location,
            JC.CreatedDate,
            JC.JobScrapingCompanyID AS ClientID,            
            0 AS TalentChannelID--DE Jobs 
        FROM [TalentArbor].[dbo].vw_JobCollectionWithLocationValueIndexed JC_Zipcode WITH (NOLOCK)
        INNER JOIN [TalentArbor].[dbo].JobCollection JC WITH (NOLOCK)
                ON JC_Zipcode.JobCollectionID = JC.JobCollectionID
        WHERE JC.JobCollectionID IN (Select VALUE FROM STRING_SPLIT (@JCRequirementIDS,','))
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
            0   AS  TalentChannelID
END


END TRY                
 BEGIN CATCH                
  EXEC uspErrorHandling;                
 END CATCH;                
END;

GO

