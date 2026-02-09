  
  
CREATE PROCEDURE [Usp_SC_IU_NotSelected]  
--==============================================        
/*        
 Author  : Haresh Kyada        
 Created On : 20 JUL 2022        
 Description : move to not selected or move candidate on not selected status/stage        
 Parameters : EXEC [dbo].[Usp_SC_IU_NotSelected]        
         
        
 -- Revised History:        
 --  Name : Sunil Patel        
 -- Date : 23/09/2022        
 -- DESC : Fix issue of unable to move candidate to not selected stage.        
  
 -- EXEC Usp_SC_IU_NotSelected 'not selected', 12349, 27355609, 14        
             
*/  
--==============================================        
@NotSubmittedComment VARCHAR(MAX) = NULL,  
@UserID INT = 0,  
@SelectionID INT = 0,  
@CompanyID INT = 1  
AS  
BEGIN  
 BEGIN TRY  
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED        
  SET NOCOUNT ON;  
  DECLARE @ID INT;  
  DECLARE @MultipleSelectionID INT = 0;  
  
  DECLARE @SPUserID INT = @UserID  
  
  --SELECT @SPUserID=UserID FROM UserMaster WITH(NOLOCK) WHERE UserEmail IN(SELECT UserEmail FROM TalentArbor.dbo.UserMaster WITH(NOLOCK) WHERE UserID=@UserID)        
   
  
  EXEC [dbo].[USP_SC_IU_MultipleSelection] 0  
            ,8 -- Not Submitted consider Not selected in TalentArbor      
            ,@SPUserID 
            ,@SelectionID 
			 ,@CompanyID  
            ,@MultipleSelectionID OUTPUT;  
  
  IF NOT EXISTS (SELECT  
     1  
    FROM [dbo].[NotSubmittedMaster] WITH (NOLOCK)  
    WHERE MultipleSelectionID = @MultipleSelectionID)  
  BEGIN  
   INSERT INTO [dbo].[NotSubmittedMaster] (NotSubmittedComment  
   , MultipleSelectionID  
   , CompanyID)  
    VALUES (@NotSubmittedComment, @MultipleSelectionID, @CompanyID);  
   SET @ID = IDENT_CURRENT('NotSubmittedMaster');  
  END;  
  ELSE  
  BEGIN  
   UPDATE [dbo].[NotSubmittedMaster]  
   SET NotSubmittedComment = @NotSubmittedComment  
   WHERE MultipleSelectionID = @MultipleSelectionID;  
   SET @ID = 1;  
  END;  
  
  EXEC [dbo].[Usp_SC_I_JobHistoryOverview] @MultipleSelectionID  
            ,'Not Selected'  
            ,@UserID  
            ,@NotSubmittedComment;  
  
  EXEC [dbo].[USP_SC_IU_SingleSelection] 8 --Not Submitted consider Not selected in TalentArbor        
             ,@SelectionID  
             ,@CompanyID;  
  SELECT  
   @ID;  
  
  SET NOCOUNT OFF;  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling; 
 END CATCH;  
END;

GO

