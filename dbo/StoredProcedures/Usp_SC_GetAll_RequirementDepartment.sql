
        
        
        
CREATE PROCEDURE[Usp_SC_GetAll_RequirementDepartment]        
-- =============================================        
-- Author:   Ravisha        
-- Create date:  19 June 2024        
-- Description:  Get all department for requirements        
-- EXEC [Usp_SC_GetAll_RequirementDepartment] NULL, 0        
       
-- =============================================        
  --  declare    
 -- Add the parameters for the stored procedure here        
 @SearchString VARCHAR(100) = NULL,      
 @ClientID    NVARCHAR(100)  =   NULL    
AS        
BEGIN        
 -- SET NOCOUNT ON added to prevent extra result sets from        
 -- interfering with SELECT statements.        
 SET NOCOUNT ON;        
        
    -- Insert statements for procedure here        
 BEGIN TRY        
  DECLARE @ClientIDs VARCHAR(1000) = NULL, @CID INT = 0        
  DECLARE @table TABLE (DepartmentID VARCHAR(100), DepartmentName VARCHAR(200), MaxVal INT);        
    DECLARE @Clienttable TABLE (ClientID VARCHAR(100));     
 
  IF @ClientID IS NOT NULL AND @ClientID <> ''       
  BEGIN          
    -- SELECT @CID = ISNULL(ClientID,-1) from TalentArbor.dbo.ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID IN (@ClientID);        
    WITH CTE AS (        
   SELECT DISTINCT DEPT.DepartmentID           
   ,DEPT.DepartmentName        
   ,(SELECT MAX(DEPT1.DepartmentID) FROM DepartmentMaster DEPT1 WITH(NOLOCK)        
   INNER JOIN RequirementMaster RM WITH(NOLOCK) on Rm.DepartmentID = DEPT.DepartmentID        
   --LEFT JOIN DepartmentClientTxn DCT WITH(NOLOCK) ON DEPT1.DepartmentID = DCT.DepartmentID        
   ) AS MaxVal        
   ,1 AS ID        
   FROM DepartmentMaster DEPT WITH (NOLOCK)        
   INNER JOIN RequirementMaster RM WITH(NOLOCK) on Rm.DepartmentID = DEPT.DepartmentID        
   --INNER JOIN DepartmentClientTxn DCT WITH(NOLOCK) ON DEPT.DepartmentID = DCT.DepartmentID        
   WHERE RM.ClientID IN ( SELECT Data from dbo.Split(@clientID,',')     )
         
  ), CTE2 AS (        
   Select DepartmentName        
   , DepartmentID        
   ,ROW_NUMBER() OVER(PARTITION BY  DepartmentID, DepartmentName ORDER BY DepartmentID) AS DuplicateCount        
   FROM CTE        
   Union ALL        
   SELECT DISTINCT B.DepartmentName        
   ,B.DepartmentID + (SELECT TOP 1 MaxVal FROM CTE) AS MaxVal        
   ,ROW_NUMBER() OVER(PARTITION BY B.DepartmentID, B.DepartmentName ORDER BY B.DepartmentID) AS DuplicateCount        
   FROM TalentArbor.dbo.DepartmentMaster B WITH (NOLOCK)        
   INNER JOIN TalentArbor.dbo.RequirementMaster RM1 WITH (NOLOCK) ON RM1.DepartmentID = B.DepartmentID        
   WHERE B.CompanyID=1 AND NOT EXISTS(SELECT 1 FROM DepartmentMaster D WITH(NOLOCK)        
   --INNER JOIN DepartmentClientTxn DCT1 WITH(NOLOCK) ON D.DepartmentID = DCT1.DepartmentID AND DCT1.ClientID  = @CID        
   WHERE D.DepartmentName = B.DepartmentName) --AND @ExcludeSourcepros = 0        
   )        
  INSERT INTO @Table (DepartmentID,DepartmentName)        
  SELECT DepartmentID,DepartmentName FROM CTE2 WHERE DuplicateCount <= 1         
  END        
  ELSE         
  BEGIN        
   WITH CTE AS (        
   SELECT DISTINCT DEPT.DepartmentID           
   ,DEPT.DepartmentName        
   ,(SELECT MAX(DEPT1.DepartmentID) FROM DepartmentMaster DEPT1 WITH(NOLOCK)        
   --LEFT JOIN DepartmentClientTxn DCT WITH(NOLOCK) ON DEPT1.DepartmentID = DCT.DepartmentID        
   ) AS MaxVal        
   ,1 AS ID        
   FROM DepartmentMaster DEPT WITH (NOLOCK)        
   INNER JOIN RequirementMaster RM on Rm.DepartmentID = DEPT.DepartmentID        
   --INNER JOIN DepartmentClientTxn DCT WITH(NOLOCK) ON DEPT.DepartmentID = DCT.DepartmentID        
  ), CTE2 AS (        
   Select DepartmentName        
   , DepartmentID        
   ,ROW_NUMBER() OVER(PARTITION BY  DepartmentID, DepartmentName ORDER BY DepartmentID) AS DuplicateCount        
   FROM CTE        
   Union ALL        
   SELECT DISTINCT B.DepartmentName        
   ,B.DepartmentID + (SELECT TOP 1 MaxVal FROM CTE) AS MaxVal        
   ,ROW_NUMBER() OVER(PARTITION BY B.DepartmentID, B.DepartmentName ORDER BY B.DepartmentID) AS DuplicateCount        
   FROM TalentArbor.dbo.DepartmentMaster B WITH (NOLOCK)        
   INNER JOIN TalentArbor.dbo.RequirementMaster RM1 WITH (NOLOCK) ON RM1.DepartmentID = B.DepartmentID        
   WHERE B.CompanyID=1        
   AND NOT EXISTS(SELECT 1 FROM DepartmentMaster D WITH(NOLOCK)        
   --LEFT JOIN DepartmentClientTxn DCT1 WITH(NOLOCK) ON D.DepartmentID = DCT1.DepartmentID        
   WHERE D.DepartmentName = B.DepartmentName        
   )--  AND @ExcludeSourcepros = 0        
   )        
         INSERT INTO @Table (DepartmentID,DepartmentName)        
            SELECT DepartmentID,DepartmentName FROM CTE2 WHERE DuplicateCount <= 1;        
  END         
        
  IF(@SearchString <> '' AND @SearchString IS NOT NULL)        
    BEGIN        
    select DISTINCT DepartmentID , DepartmentName ,COUNT(0) OVER () AS TotalCount FROM @Table        
    WHERE DepartmentName LIKE '%' + @SearchString + '%'        
    ORDER BY DepartmentID ASC        
    END        
    ELSE        
    BEGIN        
    select DISTINCT DepartmentID , DepartmentName ,COUNT(0) OVER () AS TotalCount FROM @Table        
    ORDER BY DepartmentID ASC        
  END;           
 END TRY        
 BEGIN CATCH        
  EXEC uspErrorHandling;        
 END CATCH        
 SET NOCOUNT OFF;         
END

GO

