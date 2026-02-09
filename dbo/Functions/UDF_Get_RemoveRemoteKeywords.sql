
CREATE FUNCTION [dbo].[UDF_Get_RemoveRemoteKeywords](@text VARCHAR(MAX))  
RETURNS VARCHAR(MAX)  
AS  
BEGIN  
    DECLARE @patterns TABLE (Keyword VARCHAR(MAX));  
  
    -- Insert each keyword as a separate row in the @patterns table  
    INSERT INTO @patterns (Keyword)  
    VALUES ('WFH,'),  
     ('wfh,'),  
     ('WFH'),  
     ('wfh'),  
     ('Work From Home,'),  
     ('work from home,'),  
     ('Work From Home'),  
     ('work from home'),  
     ('Fully Remote,'),  
     ('Fully Remote'),  
           ('100% Remote:'),  
           ('100% Remote'),  
           ('Remote:'),  
           ('Remote'),  
           ('Open to Hybrid or Remote:'),  
           ('Remote with'),  
           ('Fully remote role'),  
           ('Role will be Remote,'),  
           ('Remote role'),  
           ('100% remote, but'),  
           ('This role is 100% remote'),  
           ('Location: Remote'),  
           ('Fully Remote, any US time zone');  
  
    DECLARE @keyword VARCHAR(MAX);  
  
    -- Iterate through each keyword and replace it in the text  
    WHILE EXISTS (SELECT 1 FROM @patterns)  
    BEGIN  
        -- Get the first keyword  
        SELECT TOP 1 @keyword = Keyword FROM @patterns;  
          
        -- Replace the keyword in the input text  
        SET @text = REPLACE(@text, @keyword, '');  
          
        -- Remove the processed keyword from the @patterns table  
        DELETE FROM @patterns WHERE Keyword = @keyword;  
    END  
  
    -- Return the modified text  
    RETURN @text;  
END;

GO

