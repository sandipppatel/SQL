-------------------------------------------------------
CREATE PROCEDURE [usp_IU_CandidateAdditionalEmail] 
/*
	Author		:	Haresh Kyada
	Created date:	16-DEC-2016
	Description	:	Insert or update candidate additional email on profile 	
Change History 
Sr.No    Name           Date          Reason                                          Change                  
1      Sunil Jadhav  17 Jan 2025     Dupicate Emails on murge page       Added check to avoid duplicates in CandidateAdditionalEmail
*/
(@CandidateID INT = 0,
 @Emails VARCHAR(1300) = NULL)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

    DECLARE @min INT
    DECLARE @max INT
    
	DECLARE @tblEmail TABLE
        (
          rowId INT,
          Email varchar(255)
        )

    INSERT INTO @tblEmail
    SELECT * FROM (SELECT ID,[DATA]
    FROM Split(@Emails, ',') )A
	WHERE [DATA] NOT IN (SELECT Email From CandidateMaster WITH (NOLOCK) WHERE CandidateID=@CandidateID)
	AND [DATA] NOT IN (SELECT AdditionalEmail From CandidateAdditionalEmail WITH (NOLOCK) WHERE CandidateID=@CandidateID)

    SELECT @min = MIN(rowid), @max = MAX(rowid)
    FROM @tblEmail


    DELETE FROM CandidateAdditionalEmail
    WHERE CandidateID= @CandidateID
      AND AdditionalEmail NOT IN (SELECT Email FROM @tblEmail)

	DELETE FROM @tblEmail
		WHERE Email in(SELECT AdditionalEmail FROM CandidateAdditionalEmail
			WHERE CandidateID=@CandidateID)

 
    INSERT INTO CandidateAdditionalEmail(CandidateID,AdditionalEmail)
                SELECT @CandidateID,Email
				FROM @tblEmail
    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

