CREATE PROCEDURE [Usp_SC_LinkedServer_IU_CandidatePassword]   
@LinkId varchar (36) = 0  
,@PasswordHashEncoded nvarchar(4000) = NULL  
,@salt varchar(300)  
AS    
    BEGIN    
        BEGIN TRY    
            SET NOCOUNT ON;  
     
   DECLARE @varbinaryValue VARBINARY(MAX) = CONVERT(VARBINARY(MAX), @salt, 1)  
     
   Update CandidateMAster  
   SET PasswordHashEncoded = @PasswordHashEncoded,  
    Salt = @varbinaryValue  
   WHERE LinkID=@LinkID    
     
  END TRY    
        BEGIN CATCH    
            EXEC uspErrorHandling;    
        END CATCH;    
    END;

GO

