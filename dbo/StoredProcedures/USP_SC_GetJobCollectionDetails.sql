  
CREATE PROCEDURE[dbo].[USP_SC_GetJobCollectionDetails]  
-- =============================================  
-- Author:  Sunil Patel  
-- Create date: 30th March 2022  
-- Description: Get all status master list  
-- EXEC USP_SC_GetJobCollectionDetails 6725632,110,2   
  
-- Revised History:  
--  Name : Sunil Patel  
-- Date : 05/09/2022  
-- DESC : Use scalar function to get job Requisition number  
  
-- Revised History:  
--  Name : Vishakha Thorave  
-- Date : 30 june 2022  
-- DESC : added column to check if posted into SourceAbled and SourcePros  
  
-- =============================================  
-- Add the parameters for the stored procedure here  
@JobCollectionID AS INT = 0,  
@ClientID INT = 0,  
@TalentChannelID INT = 2  
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY  
  
  IF @TalentChannelID = 3  
  BEGIN  
  
   -- SET @ClientID = (SELECT TOP 1 ClientID FROM TalentArbor.dbo.ClientAtsTxn CT WITH(NOLOCK) WHERE CT.MappingClientID = @ClientID)  
  
   IF @JobCollectionID = 0  
   BEGIN      
    SELECT * FROM TalentArbor.dbo.UDF_SC_GetTAJobReqNo(@ClientID,0,@TalentChannelID)   
   END  
   ELSE  
   BEGIN  
     SELECT JC.JobTitle  
     ,JC.JobDescription as Description  
     ,JC.ZipCode  
     ,JCE.Experience  
     ,JM.JobTitleID  
      --,(SELECT TOP 1 ValueText FROM ClientPreferenceTxn  WITH (NOLOCK) WHERE ClientID = @ClientId AND KeyText='SourcingMethod') AS SourcingMethod  
     ,(SELECT TOP 1 AccountManagerID FROM ClientHolding CH WITH (NOLOCK) WHERE CH.ClientID = @ClientId) AS AccountManagerID  
     --,ISNULL(TalentArbor.dbo.UDF_SC_GetJobRequisitionNumber(3,@ClientID),'') AS RequirementCode --Employer Login  
     ,(SELECT RequirementCode FROM TalentArbor.dbo.UDF_SC_GetTAJobReqNo(@ClientID,0,@TalentChannelID)) AS RequirementCode --Employer Login  
    ,(SELECT RequirementCode_Display FROM TalentArbor.dbo.UDF_SC_GetTAJobReqNo(@ClientID,0,@TalentChannelID)) AS RequirementCode_Display --Employer Login  
     ,COALESCE ((select top 1 1  from JobPostTxn WITH (NOLOCK)  
            where JobCollectionID = JC.JObCollectionID and TalentChannelID = 2),0) IsPostedSourceAble  
     ,COALESCE ((select top 1 1  from JobPostTxn WITH (NOLOCK)   
            where JobCollectionID = JC.JObCollectionID and TalentChannelID = 3),0)  IsPostedSourcePros  
     FROM  
     JobCollection JC  WITH (NOLOCK)  
     LEFT JOIN JobCollectionExtension JCE WITH (NOLOCK) on JC.JobCollectionID = JCE.JObCollectionID  
     LEFT JOIN JobTitleMaster JM WITH (NOLOCK) on JC.JobTitle = JM.JobTitleTExt  
     WHERE JC.JobCollectionID=@JobCollectionID  
    END  
   END  
   ELSE  
   BEGIN  
  
   IF @JobCollectionID = 0  
   BEGIN  
    SELECT * FROM UDF_SC_GetTAJobReqNo(@ClientID,0,@TalentChannelID)
   END  
   ELSE  
   BEGIN  
    SELECT JC.JobTitle  
    ,JC.JobDescription as Description  
    ,JC.ZipCode  
    ,JCE.Experience  
    ,JM.JobTitleID  
    -- ,(SELECT TOP 1 ValueText FROM ClientPreferenceTxn  WITH (NOLOCK) WHERE ClientID = @ClientId AND KeyText='SourcingMethod') AS SourcingMethod  
    ,(SELECT TOP 1 AccountManagerID FROM ClientHolding CH WITH (NOLOCK) WHERE CH.ClientID = @ClientId) AS AccountManagerID  
    ,(SELECT RequirementCode FROM UDF_SC_GetTAJobReqNo(@ClientID,0,@TalentChannelID)) AS RequirementCode --Employer Login  
    ,(SELECT RequirementCode_Display FROM UDF_SC_GetTAJobReqNo(@ClientID,0,@TalentChannelID)) AS RequirementCode_Display --Employer Login  
    ,COALESCE ((select top 1 1  from JobPostTxn WITH (NOLOCK)  
            where JobCollectionID = JC.JObCollectionID and TalentChannelID = 2),0) IsPostedSourceAble  
    ,COALESCE ((select top 1 1  from JobPostTxn WITH (NOLOCK)   
            where JobCollectionID = JC.JObCollectionID and TalentChannelID = 3),0)  IsPostedSourcePros  
    FROM  
    JobCollection JC  WITH (NOLOCK)  
    LEFT JOIN JobCollectionExtension JCE WITH (NOLOCK) on JC.JobCollectionID = JCE.JObCollectionID  
    LEFT JOIN JobTitleMaster JM WITH (NOLOCK) on JC.JobTitle = JM.JobTitleTExt  
    WHERE JC.JobCollectionID=@JobCollectionID  
   END  
   END  
 END TRY  
 BEGIN CATCH     
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO

