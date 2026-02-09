CREATE   PROCEDURE [dbo].[Beta_usp_Get_SourceHiringMaster]
------------------------------------------------------------------------------------------------------
-- Author  : Abhishek Thakur                     
-- Create date : 25- Aug-2025                      
-- Description : Get Source Hiring Master  for Source Details                     
-- Exec [Beta_usp_Get_SourceHiringMaster] 
------------------------------------------------------------------------------------------------------
AS  
BEGIN  
    SET NOCOUNT ON;  
      SELECT   
        SourceHiringID,  
        SourceHiringName  
    FROM SourceHiringMaster WITH (NOLOCK)  
    ORDER BY SourceHiringID;  
END

GO

