  
CREATE PROCEDURE [Usp_SC_Get_CandidateNotesByCandidateID]  
-- =============================================  
-- Author:  Aravindhan R  
-- Create date: 14-June-2022  
-- Description: Get candidateNotes By CandidateID  
-- EXEC Usp_SC_Get_CandidateNotesByCandidateID 110,5158,'tes'  
-- =============================================   
@ClientID AS INT = 0,  
@CandidateID AS INT = 0,  
@Keywords varchar(Max) = ''  
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY  
 --SELECT @ClientID = ClientID FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID  
  SELECT CN.CandidateNotesID  
     ,CN.CandidateID  
     ,CN.Notes  
     ,CN.CompanyID  
     ,CN.CreatedDate  
     ,UM.DisplayUserName AS CreatedBy  
     ,UM.UserEmail As CreatedByEmail  
  FROM [dbo].[CandidateNotes] CN WITH (NOLOCK)   
  INNER JOIN ClientUserTxn CUT WITH (NOLOCK) ON CUT.UserID = CN.CreatedBy  
  INNER JOIN Usermaster UM WITH (NOLOCK) ON UM.UserID = CN.CreatedBy  
  WHERE  CUT.ClientID = @ClientID AND CN.CandidateID = @CandidateID AND CN.Notes like '%'+@Keywords+'%'  
  
 END TRY  
 BEGIN CATCH   
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO

