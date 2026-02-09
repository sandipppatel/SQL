CREATE FUNCTION [dbo].[UDF_SC_GetJobRequisitionNumber]  
-- =============================================  
-- Author:  Sunil Patel  
-- Create date: 9th May 2022  
-- Description: Get Job Requisition No  
-- SELECT dbo.UDF_SC_GetJobRequisitionNumber (3,1381)  
  
-- Revised History:  
--  Name : Sunil Patel  
-- Date : 05/10/2022  
-- DESC : Remove extra dash character is shortname is empty  
  
-- =============================================  
-- -- Add the parameters for the function here  
(  
@LoginType AS INT = 3, --3:Employer Login,-1:Admin Login  
@ClientID INT = 0  
)  
RETURNS VARCHAR(MAX)  
AS  
BEGIN  
  
 DECLARE @ResultVar VARCHAR(500) = ''  
    
 IF @LoginType = 3  
 BEGIN  
	 declare @ClientCode varchar(90)
	   
	  SET @ClientCode= (SELECT
    (SELECT LEFT(value, 1) 
     FROM STRING_SPLIT(clientname, ' ')
     FOR XML PATH('')) AS FirstLetters
	FROM clientmaster WITH(NOLOCK) WHERE ClientID=@ClientID);

 SET @ResultVar = (SELECT Concat('RCI-',CASE WHEN CM.ParentClientID<>''  THEN (SELECT CASE WHEN ShortName<>'' THEN Concat(ShortName ,'-') ELSE '' END FROM ClientMaster where ClientID = CM.ParentClientID) ELSE '' END, CASE WHEN CM.ShortName<>'' THEN Concat
(CM.ShortName,'-') else  CASE WHEN @ClientCode<>'' THEN Concat(@ClientCode ,'-') ELSE '' END  END,  
    (SELECT   
     CASE WHEN (select count(1) from RequirementMaster  WITH (NOLOCK))> 0 THEN   
      (SELECT TOP 1 (isnull(RequirementID,0)+1)  from RequirementMaster WITH (NOLOCK) order by RequirementID desc)  
     ELSE 1 END)  
    ) AS RequirementCode  
    FROM ClientMaster CM  WITH (NOLOCK)  
    WHERE CM.ClientID = @ClientID)   
 END  
 ELSE IF @LoginType = -1  
 BEGIN  
   SET @ResultVar = (SELECT Concat('RCI-',  
    (SELECT   
     CASE WHEN (select count(1) from RequirementMaster  WITH (NOLOCK))> 0 THEN   
      (SELECT TOP 1 (isnull(RequirementID,0)+1)  from RequirementMaster WITH (NOLOCK) order by RequirementID desc)  
     ELSE 1 END)  
    ) AS RequirementCode  
    FROM ClientMaster CM  WITH (NOLOCK)  
    WHERE CM.ClientID = @ClientID)  
 END    
    
 RETURN @ResultVar  
END

GO

