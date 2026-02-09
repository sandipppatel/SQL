 
CREATE PROCEDURE dbo.ExportResumeToFile
    @ResumeID INT,
    @ExportPath NVARCHAR(4000)  -- folder path only, e.g., 'C:\Resumes\'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @FileName NVARCHAR(400), @FileExtension NVARCHAR(10), @FullFilePath NVARCHAR(450);
    DECLARE @FileContent VARBINARY(MAX);

    -- Fetch file data
    SELECT 
        @FileName = FileName,
        @FileExtension = FileExtension,
        @FileContent = FileContent
    FROM dbo.SubmissionResume
    WHERE ResumeID = @ResumeID;

    IF @FileName IS NULL
    BEGIN
        RAISERROR('ResumeID not found', 16, 1);
        RETURN;
    END;

    -- Ensure full file path
    SET @FullFilePath = @ExportPath + @FileName;

    DECLARE @ObjectToken INT;

    -- Use OLE Automation to write file
    EXEC sp_OACreate 'ADODB.Stream', @ObjectToken OUTPUT;
    EXEC sp_OASetProperty @ObjectToken, 'Type', 1; -- Binary
    EXEC sp_OAMethod @ObjectToken, 'Open';
    EXEC sp_OAMethod @ObjectToken, 'Write', NULL, @FileContent;
    EXEC sp_OAMethod @ObjectToken, 'SaveToFile', NULL, @FullFilePath, 2; -- Overwrite
    EXEC sp_OAMethod @ObjectToken, 'Close';
    EXEC sp_OADestroy @ObjectToken;

    PRINT 'File exported to ' + @FullFilePath;
END;

GO

