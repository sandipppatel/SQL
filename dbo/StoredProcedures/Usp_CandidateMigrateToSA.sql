CREATE PROCEDURE [dbo].[Usp_CandidateMigrateToSA]  
/*  
-- =============================================  
Author  : Sandip Patel  
Created On : 05/10/2020  
Description : migrate the candidate profile to SourceAbled.   
Parameters :  
   EXEC  [dbo].[Usp_CandidateMigrateToSA]  
    //Will provide you param soon    
  
-----Add the parameters for the stored procedure here    
DECLARE   
*/  
@CandidateID INT      = 0, --1242974, --1241124,  
@Email       VARCHAR(255)    = NULL, --'gayle@kxip.com',--'kapilkumarSP@rangam.com',  
@Mobile      VARCHAR(15)     = NULL   
AS  
BEGIN  
	BEGIN TRY             
		-- SET NOCOUNT ON added to prevent extra result sets from  
		SET NOCOUNT ON; 
		
		DECLARE @ID INT= 0, @CreatedOrModifiedBy INT= 1, @AddressID INT= 0, @SACompanyID INT = 0; 
		
		SELECT @SACompanyID = CAST(KeyValue AS INT) FROM AppConfig WITH (NOLOCK) 
		WHERE KeyText='RCI.Company.SourceAbled';
			
		IF EXISTS(SELECT 1 FROM CandidateMaster WITH (NOLOCK) WHERE (Email = @Email OR @Mobile = Home) AND CompanyID=@SACompanyID )  
		BEGIN        
			--SELECT 0;     
			RETURN;  
		END  

		--IF EXISTS(SELECT 1 FROM  SourceAbled.[dbo].[CandidateMaster] WITH (NOLOCK) 
		--WHERE Email = @Email OR @Mobile = Home )  
		--BEGIN  
		--	--SELECT 0;     
		--	RETURN;  
		--END  
  
		Select @CandidateID = CandidateID  
		From CandidateMaster WITH(NOLOCK) 
		Where Email = @Email OR @Mobile in (Home,Work,Mobile)  
  
		EXEC [dbo].[Usp_IU_CandidateMigrateTxn]  
			@CandidateMigrateTxnID = 0, 
			@CandidateID = @CandidateID, 
			@IsMoved = 0, 
			@SACandidateID = NULL;  
              
		DECLARE @CandMigrateTxnID INT  = 0;  
		Select @CandMigrateTxnID = CandidateMigrateTxnID 
		from CandidateMigrateTxn WITH(NOLOCK) 
		WHERE CandidateID = @CandidateID;  
      
		--EXEC SourceAbled.[dbo].[Usp_CandidateImportFromSP]  
		--EXEC [RANGAMGS].SourceAbled.[dbo].[Usp_CandidateImportFromSP_New]  @CandidateID, @CandMigrateTxnID;  
                   
		--SELECT 1;    
        SET NOCOUNT OFF;  
    END TRY  
    BEGIN CATCH  
		--SELECT 0;  
		EXEC dbo.uspErrorHandling     
        END CATCH;  
END;

GO

