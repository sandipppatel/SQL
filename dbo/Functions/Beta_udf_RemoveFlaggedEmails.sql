CREATE FUNCTION [dbo].[Beta_udf_RemoveFlaggedEmails]    
(    
    @EmailList NVARCHAR(MAX) -- Input list of emails with both comma and semicolon as separators    
)    
-- =============================================      
-- Author  : Brajesh Kumar    
-- Create date : 12-Sep-2024    
-- Description : Remove flagged emails    
-- Parameters : Select dbo.Beta_udf_RemoveFlaggedEmails('moin@rangam.com;zippy@yahoo.com;prakash123@rangam.com')    
RETURNS NVARCHAR(MAX)    
AS    
BEGIN    
    DECLARE @Email NVARCHAR(255)    
    DECLARE @Result NVARCHAR(MAX) = ''    
    DECLARE @XML XML    
    
    -- Replace both ',' and ';' with a common delimiter ';'    
    SET @EmailList = REPLACE(REPLACE(@EmailList, ',', ';'), ';', ';')    
    
    -- Convert the list into XML format    
    SET @XML = CAST('<A>' + REPLACE(@EmailList, ';', '</A><A>') + '</A>' AS XML)    
    
    -- Loop through each email in the input list    
    DECLARE EmailCursor CURSOR FOR    
    SELECT T.c.value('.', 'NVARCHAR(255)')    
    FROM @XML.nodes('/A') T(c)    
    
    OPEN EmailCursor    
    FETCH NEXT FROM EmailCursor INTO @Email    
    
    WHILE @@FETCH_STATUS = 0    
    BEGIN    
        -- Check if the email exists in flagged candidates    
        IF NOT EXISTS (    
            SELECT 1     
            FROM CandidateFlag CF WITH (NOLOCK)    
            INNER JOIN candidatemaster CM WITH (NOLOCK) ON CM.CandidateID = CF.CandidateID    
            WHERE CM.Email = @Email AND CF.FlagID IN (4, 8, 11, 14)  
        ) OR (lower(@Email) LIKE '%@rangam.com' and EXISTS (SELECT 1 FROM UserMaster UM WITH (NOLOCK) WHERE @Email = UM.UserEmail AND UM.IsActive=1)) 
        BEGIN    
            -- Append non-matching email to the result    
            SET @Result = @Result + @Email + ';'    
        END    
    
        FETCH NEXT FROM EmailCursor INTO @Email    
    END    
    
    CLOSE EmailCursor    
    DEALLOCATE EmailCursor    
    
    -- Remove trailing semicolon and return the result    
    IF LEN(@Result) > 0    
        SET @Result = LEFT(@Result, LEN(@Result) - 1)    
    
    RETURN @Result    
END

GO

