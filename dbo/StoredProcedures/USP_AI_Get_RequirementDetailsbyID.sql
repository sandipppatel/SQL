CREATE PROCEDURE [dbo].[USP_AI_Get_RequirementDetailsbyID]    
-- =============================================   
--  Author : Sandip Patel.   
-- Create date : 06 March 2024   
-- Description : Fet requirementDetails   
--==============================================  
--Sr.No    Name          Date                  Change  
--1     Sunil Jadhav   24 June 2025        Added Job collection logic  
--==============================================   
@RequirementID INT  = 0 ,   
 
@SourceID int  = 0   
AS   
BEGIN   
 BEGIN TRY   
  -- SET NOCOUNT ON added to prevent extra result sets from   
  SET NOCOUNT ON;   
IF @SourceID <>3  
BEGIN  
  SELECT top 1 rm.RequirementID,  
  jtm.JobTitleText, 
  rm.RequirementJobDescription, 
  cm.ClientName,  
  rm.CreatedDate,  
  rr.PayRateToCandidate   
  from requirementmaster as rm WITH(NOLOCK)   
  inner join JobTitleMaster as jtm WITH(NOLOCK)on rm.JobTitleID = jtm.JobTitleID   
  inner join ClientMaster as cm WITH(NOLOCK)on cm.ClientID = rm.ClientID   
  inner join RequirementRate as rr WITH(NOLOCK)on rr.RequirementID = rm.RequirementID     
    WHERE RM.RequirementID  = @RequirementID   
END  
ELSE  
   IF @SourceID =3 
   BEGIN 
SELECT top 1 JC.JobCollectionID AS RequirementID ,  
  JC.JobTitle AS JobTitleText, 
  JC.JobDescription AS RequirementJobDescription, 
  JC.Client as ClientName,  
  JC.CreatedDate,  
  NULL AS PayRateToCandidate 
  from JobCollection as JC WITH(NOLOCK) 
  WHERE JC.JobCollectionID  = @RequirementID 
END 
 
 
 
  SET NOCOUNT OFF;   
 END TRY   
   BEGIN CATCH   
  EXEC dbo.uspErrorHandling   
   END CATCH;   
END

GO

