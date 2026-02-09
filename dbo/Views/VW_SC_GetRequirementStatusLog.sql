CREATE VIEW [dbo].[VW_SC_GetRequirementStatusLog]    
AS    
    
SELECT     
    ISNULL(RSC.RequirementID,RST.RequirementID) AS RequirementID,     
    ISNULL(RSC.StatusID,RST.StatusID) AS StatusID,     
 SM.StatusName,    
    MAX(ISNULL(RSC.CreatedDate, RST.ModifiedStatusDate)) AS CreatedDate    
FROM     
    dbo.RequirementStatusTxn AS RST WITH (NOLOCK)     
LEFT OUTER JOIN    
    dbo.RequirementStatusCommentTxn AS RSC WITH (NOLOCK)     
    ON RSC.RequirementID = RST.RequirementID    
LEFT OUTER JOIN StatusMaster SM WITh(NOLOCK) ON ISNULL(RSC.StatusID,RST.StatusID) = SM.StatusID    
GROUP BY     
    ISNULL(RSC.RequirementID,RST.RequirementID),    
 ISNULL(RSC.StatusID,RST.StatusID),    
 SM.StatusName

GO

