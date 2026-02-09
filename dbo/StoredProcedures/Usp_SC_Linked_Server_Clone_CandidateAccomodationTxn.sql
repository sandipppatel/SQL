
CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidateAccomodationTxn]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: -02 JAN 2025
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@CAT_LinkID UNIQUEIDENTIFIER=NULL ,
@CAT_IsAccomodationRequired BIT=0 ,
@CAT_CandidateNotes VARCHAR(500) =NULL,
@CAT_IsActive BIT=0 ,
@CAT_AccomodationText VARCHAR(50)=NULL,
@CompanyID INT=1
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;
		DECLARE 
		@AccomodationID INT;  
  
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID
		SELECT @AccomodationID=AccomodationID FROM AccomodationMaster WITH(NOLOCK) WHERE AccomodationText=@CAT_AccomodationText

IF(@CandidateID>0 AND @AccomodationID>0)  
   BEGIN  
    IF (@CAT_LinkID IS NOT NULL)  
     BEGIN  
      IF NOT EXISTS (SELECT TOP 1 1  
       FROM CandidateAccomodationTxn WITH (NOLOCK)  
       WHERE LinkID = @CAT_LinkID)  
       BEGIN  
        INSERT INTO CandidateAccomodationTxn (CandidateID,IsAccomodationRequired,CandidateNotes,CreatedDate,
			CreatedBy,IsActive,AccomodationID,LinkID)  
        VALUES (@CandidateID, @CAT_IsAccomodationRequired,@CAT_CandidateNotes,GETDATE(),55,@CAT_IsActive,@AccomodationID,@CAT_LinkID);  
       END;  
      ELSE       
       BEGIN  
        UPDATE CandidateAccomodationTxn  
        SET IsAccomodationRequired = @CAT_IsAccomodationRequired
		,CandidateNotes=@CAT_CandidateNotes
		,IsActive=@CAT_IsActive
		,AccomodationID=@AccomodationID
        WHERE LinkID = @CAT_LinkID  
       END;  
     END;  
   END    
	
	END TRY
	BEGIN CATCH		
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

