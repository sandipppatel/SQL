CREATE PROCEDURE [Beta_Usp_Get_RedeploymentConsultantNote]  
-- =============================================  
-- Author:   Shailesh Desai  
-- Create date : 25-JAN-2023  
-- Description : Redeployment Consultant Note for individual ID  
-- Parameters : Exec [Beta_Usp_Get_RedeploymentConsultantNote] @ID=1  
-- =============================================  
------------------------------------------------------------------------------------------------------  
--SrNo.	UpdatedDate		UpdatedBy		Description  
--1		23-Feb-2024		Kruti tur       Changed date format as per document (mm/dd/yyyy) - 10096  
--2		12 NOV 2024		Haresh Kyada	replace date format mm-dd-yyyy to MM/dd/yyyy standard in Sourcepros									
------------------------------------------------------------------------------------------------------  
@OfferAcceptedID INT = 0,  
@CandidateID INT = 0,  
@CompanyID INT = 1  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
             SELECT ID,  
                    FileDocument,  
                    FileType,  
                    FileExtension,  
                    [FileName],  
                    [Notes],  
                    UserName =  
             (  
                 SELECT TOP 1 DisplayUserName  
                 FROM UserMaster UM WITH (NOLOCK)  
                 WHERE UM.UserID = RedeploymentConsultantNote.CreatedOrModifiedBy  
             ),  
     FORMAT([CreatedDate], 'MM/dd/yyyy') AS CreatedDate
             FROM RedeploymentConsultantNote WITH (NOLOCK)  
             WHERE ((@OfferAcceptedID > 0 AND OfferAcceptedID = @OfferAcceptedID) OR (@CandidateID > 0 AND CandidateID = @CandidateID))  
      
               
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

