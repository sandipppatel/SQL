

CREATE PROCEDURE [dbo].[Usp_Get_UsersByParentUserID]                
-- =============================================                
-- Author      : Sunil Jadhav                
-- Create date : 04-09-2025                
-- Description : Users By Parent UserID                 
-- EXEC [Usp_Get_UsersByParentUserID] @LogInUserID=2226             
-- ==============================================         
      
--DECLARE              
@LogInUserID INT  = 0              
      
AS                
BEGIN                
    BEGIN TRY                
        -- Prevent extra result sets                
    SET NOCOUNT ON;                
            
   
    IF OBJECT_ID('tempdb..#tblUsers') IS NOT NULL                  
    BEGIN                  
        DROP TABLE #tblUsers                  
    END               
            
   CREATE TABLE #tblUsers (UserID int,ParentUserID int)   
   
   DECLARE @tblUser TABLE (UserID int,ParentUserID int)                  

   ;WITH Selects AS (                  
     SELECT d.userID,d.ParentUserID as ParentUserID                  
     FROM UserReportAuthority d  WITH(NOLOCK)       
        INNER JOIN UserMaster UM WITH(NOLOCK) ON D.UserID =UM.UserID     
     WHERE   UM.UserID =@LogInUserID  
     UNION ALL                  
     SELECT  t.UserID,  t.ParentUserID                   
     FROM    UserReportAuthority t WITH(NOLOCK)     
        INNER JOIN UserMaster UM WITH(NOLOCK)  ON T.UserID =UM.UserID     
      INNER JOIN Selects s ON t.ParentUserID = s.userID      
    )     
      
   INSERT INTO #tblUsers(UserID,ParentUserID)                  
   SELECT  s.UserID,ISNULL(s.ParentUserID,s.UserID)                  
   FROM Selects s    
        INNER JOIN UserMaster UM WITH(NOLOCK)  ON s.UserID =UM.UserID     
        WHERE  UM.IsActive = 1; 
		
 --SELECT * FROM #tblUsers


  IF OBJECT_ID('tempdb..#FinalUsers') IS NOT NULL                  
    BEGIN                  
        DROP TABLE #FinalUsers                  
    END               
CREATE TABLE   #FinalUsers (UserID INT )    



 IF Exists (SELECT 1 FROM #tblUsers WHERE ParentUserID=@LogInUserID)
 BEGIN
 INSERT INTO #FinalUsers
 SELECT T.UserID 
	  FROM #tblUsers T
	  LEFT JOIN UserMaster UM  WITH (NOLOCK) ON T.UserID=UM.UserID 	  	             
	  WHERE t.ParentUserID=@LogInUserID   
      UNION 
	  SELECT DISTINCT T.ParentUserID 
	  FROM #tblUsers T
	  LEFT JOIN UserMaster UM  WITH (NOLOCK) ON T.ParentUserID=UM.UserID  	  	             
	  WHERE t.ParentUserID=@LogInUserID  
 END 
 ELSE IF NOT EXISTS (SELECT 1 FROM #tblUsers WHERE ParentUserID=@LogInUserID)
BEGIN
INSERT INTO #FinalUsers
 Select DISTINCT T.UserID
	  FROM #tblUsers T
	  INNER JOIN UserMaster UM  WITH (NOLOCK) ON T.UserID=UM.UserID 	  	             
	  WHERE t.UserID=@LogInUserID 
END 



    SELECT UM.UserID ,UM.DisplayUserName,UM.RoleID 
	  FROM #FinalUsers T
	  INNER JOIN UserMaster UM  WITH (NOLOCK) ON T.UserID=UM.UserID 	  	             
	  












    
   --   WITH CTE AS (SELECT UM.UserID ,UM.DisplayUserName,UM.RoleID 
	  --FROM #tblUsers T
	  --LEFT JOIN UserMaster UM  WITH (NOLOCK) ON T.UserID=UM.UserID 	  	             
	  --WHERE t.ParentUserID=@LogInUserID   
   --   UNION 
	  --SELECT DISTINCT UM.UserID ,UM.DisplayUserName,UM.RoleID 
	  --FROM #tblUsers T
	  --LEFT JOIN UserMaster UM  WITH (NOLOCK) ON T.ParentUserID=UM.UserID  	  	             
	  --WHERE t.ParentUserID=@LogInUserID 
	  --)
	  --SELECT UM.UserID ,UM.DisplayUserName,UM.RoleID 
	  --FROM #tblUsers T
	  --LEFT JOIN UserMaster UM  WITH (NOLOCK) ON T.UserID=UM.UserID 	  
	  --LEFT JOIN CTE ON CTE.UserID=UM.UserID
	  --WHERE t.UserID=@LogInUserID 
		  
        SET NOCOUNT OFF;                
    END TRY                
    BEGIN CATCH              
        -- Error handling                
        EXEC dbo.uspErrorHandling;                
    END CATCH;                
END

GO

